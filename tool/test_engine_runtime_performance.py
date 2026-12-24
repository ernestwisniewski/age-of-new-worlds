#!/usr/bin/env python3
"""Exercise diagnostic reports and the pinned engine runtime-performance gate."""

from __future__ import annotations

import csv
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any


REPO_ROOT = Path(__file__).resolve().parent.parent
CHECKER = REPO_ROOT / "tool/check_engine_runtime_performance.py"
BASELINE = Path("engine/quality/performance_baseline.json")
KEY = "runtime_dispatch_accepted/1200/1"
PORTABLE_KEY = f"runtime/{KEY}"
HEADER = [
    "workload",
    "tiles",
    "units",
    "iterations",
    "allocations",
    "reallocations",
    "allocated_bytes",
    "payload_bytes",
    "signature",
    "median_ns",
    "p95_ns",
]


class Fixture:
    def __init__(self, root: Path) -> None:
        self.root = root
        self.policy_path = root / "policy.json"
        self.environment_path = root / "environment.json"
        self.csv_path = root / "benchmark.csv"
        self.report_path = root / "report.json"
        (root / BASELINE).parent.mkdir(parents=True)
        self.command("uname", "echo arm64")
        self.command("rustc", "test -f quality/performance_baseline.json && echo fixture-rustc")
        self.command("sw_vers", """case "$1" in
    -productName) echo macOS ;;
    -productVersion) echo fixture ;;
    *) exit 1 ;;
esac""")
        self.command("sysctl", """case "$2" in
    hw.memsize) echo 1024 ;;
    hw.model) echo fixture-model ;;
    machdep.cpu.brand_string) echo fixture-processor ;;
    *) exit 1 ;;
esac""")
        self.command("cargo", """case "$1" in
    --version) echo fixture-cargo ;;
    bench) /bin/cat ../benchmark.csv ;;
    *) exit 1 ;;
esac""")
        self.reset()

    def command(self, name: str, script: str) -> None:
        path = self.root / name
        path.write_text(f"#!/bin/sh\n{script}\n", encoding="utf-8")
        path.chmod(0o700)

    def reset(self) -> None:
        environment = {
            "operatingSystem": "macOS",
            "operatingSystemVersion": "fixture",
            "architecture": "arm64",
            "hardwareModel": "fixture-model",
            "processor": "fixture-processor",
            "memoryBytes": 1024,
            "rustc": "fixture-rustc",
            "cargo": "fixture-cargo",
        }
        self.policy = {
            "schemaVersion": 2,
            "owner": "engine-runtime",
            "reviewedDate": "2099-01-01",
            "environment": environment,
            "measurement": {
                "benchmark": "aonw_local_runtime/runtime",
                "profile": "bench",
                "threads": 1,
                "warmupIterations": 3,
                "sampleIterations": 20,
                "setup": "outside",
            },
            "budgets": {
                KEY: {
                    "maxP95Ns": 100,
                    "maxAllocations": 10,
                    "maxAllocatedBytes": 1000,
                    "maxPayloadBytes": 0,
                }
            },
        }
        self.row = {
            "workload": "runtime_dispatch_accepted",
            "tiles": "1200",
            "units": "1",
            "iterations": "20",
            "allocations": "10",
            "reallocations": "2",
            "allocated_bytes": "1000",
            "payload_bytes": "0",
            "signature": "0000000000000001",
            "median_ns": "50",
            "p95_ns": "100",
        }
        self.baseline = json.loads((REPO_ROOT / BASELINE).read_text(encoding="utf-8"))
        self.baseline["provenance"].update(
            rustc="fixture-rustc", cargo="fixture-cargo", reviewedDate="2099-01-02"
        )
        self.ceiling = self.baseline["ceilings"][PORTABLE_KEY]
        self.ceiling[0] = self.row["signature"]
        self.baseline["ceilings"] = {PORTABLE_KEY: self.ceiling}
        self.environment_path.write_text(json.dumps(environment), encoding="utf-8")

    def run(self, mode: str = "check", *args: str) -> subprocess.CompletedProcess[str]:
        self.policy_path.write_text(json.dumps(self.policy), encoding="utf-8")
        (self.root / BASELINE).write_text(json.dumps(self.baseline), encoding="utf-8")
        with self.csv_path.open("w", encoding="utf-8", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=HEADER)
            writer.writeheader()
            writer.writerow(self.row)
        self.report_path.unlink(missing_ok=True)
        # No probe or benchmark may fall back to the real host.
        return subprocess.run(
            [
                sys.executable,
                str(CHECKER),
                mode,
                "--repo-root",
                str(self.root),
                "--policy",
                str(self.policy_path),
                "--report",
                str(self.report_path),
                *args,
            ],
            env={**os.environ, "PATH": str(self.root)},
            capture_output=True,
            text=True,
            check=False,
        )

    def report(self, status: str, *, diagnostic: bool = False) -> dict[str, Any]:
        report = json.loads(self.report_path.read_text(encoding="utf-8"))
        if (
            report["status"] != status
            or report["diagnosticOnly"] is not diagnostic
            or report["baselineReviewedDate"] != "2099-01-02"
            or (status == "failed" and not report["differences"])
            or (status == "passed" and report["differences"])
        ):
            raise RuntimeError(f"incorrect {status} report: {report}")
        return report


def expect_failure(result: subprocess.CompletedProcess[str], reason: str) -> None:
    if result.returncode == 0 or reason not in result.stderr:
        raise RuntimeError(f"expected rejection for {reason}: {result.stderr or result.stdout}")


def check_measurements(fixture: Fixture) -> None:
    result = fixture.run()
    if result.returncode:
        raise RuntimeError(f"baseline fixture failed: {result.stderr}")
    fixture.report("passed")
    for field, value, reason in (
        ("p95_ns", "101", "p95Ns budget exceeded"),
        ("allocations", "11", "allocations budget exceeded"),
        ("allocated_bytes", "1001", "allocatedBytes budget exceeded"),
        ("payload_bytes", "1", "payloadBytes budget exceeded"),
        ("signature", "0000000000000002", "result signature differs"),
        ("iterations", "19", "sample count differs"),
        ("workload", "runtime_snapshot", "required performance workload is missing"),
    ):
        fixture.reset()
        fixture.row[field] = value
        expect_failure(fixture.run(), reason)
        if not any(reason in message for message in fixture.report("failed")["differences"]):
            raise RuntimeError(f"failed check omitted {reason}")
    fixture.reset()
    fixture.policy["environment"]["hardwareModel"] = "different-model"
    fixture.row["p95_ns"] = "invalid"
    expect_failure(fixture.run(), "pinned environment differs for hardwareModel")
    if fixture.report("failed")["workloads"]:
        raise RuntimeError("strict check measured an unqualified host")


def check_policy(fixture: Fixture) -> None:
    fixture.reset()
    fixture.policy["schemaVersion"] = 1
    expect_failure(fixture.run("validate-policy"), "performance policy identity differs")
    if fixture.report_path.exists():
        raise RuntimeError("policy validation overwrote the runtime report")
    fixture.reset()
    fixture.policy["compatibilityMode"] = True
    expect_failure(fixture.run(), "policy keys differ")
    fixture.reset()
    fixture.policy["budgets"][KEY]["signature"] = fixture.row["signature"]
    expect_failure(fixture.run(), "unknown=['signature']")
    fixture.reset()
    fixture.baseline["ceilings"] = {f"engine/{KEY}": fixture.ceiling}
    expect_failure(fixture.run(), "missing from performance baseline")
    fixture.reset()
    fixture.baseline["provenance"]["rustc"] = "other-compiler"
    expect_failure(fixture.run(), "baseline differs for rustc")
    fixture.reset()
    fixture.ceiling[0] = None
    expect_failure(fixture.run(), "performance signature differs")
    fixture.reset()
    fixture.ceiling[1] = 21
    expect_failure(fixture.run(), "exceeds sample count")
    fixture.reset()
    fixture.ceiling[0] = "0000000000000002"
    expect_failure(fixture.run(), "result signature differs")
    fixture.row["signature"] = fixture.ceiling[0]
    result = fixture.run()
    if result.returncode:
        raise RuntimeError(f"updated portable signature rejected: {result.stderr}")


def check_diagnostics(fixture: Fixture) -> None:
    fixture.reset()
    host = ["--environment-json", str(fixture.environment_path)]
    data = ["--benchmark-csv", str(fixture.csv_path)]
    for args in (host, data):
        expect_failure(fixture.run("check", *args), "only allowed in report mode")
    result = fixture.run("report", *host, *data)
    if result.returncode:
        raise RuntimeError(f"baseline report failed: {result.stderr}")
    baseline = fixture.report("diagnostic", diagnostic=True)
    if baseline["differences"] or baseline["environmentErrors"]:
        raise RuntimeError("baseline report produced unexpected differences")

    fixture.command("sysctl", "echo 'access denied' >&2\nexit 1")
    fixture.row.update(
        signature="0000000000000002", allocations="11", p95_ns="101", iterations="19"
    )
    other = "runtime_dispatch_accepted/1200/64"
    fixture.policy["budgets"][other] = fixture.policy["budgets"][KEY]
    fixture.baseline["ceilings"][f"runtime/{other}"] = fixture.ceiling
    result = fixture.run("report")
    if result.returncode or "No release check performed" not in result.stdout:
        raise RuntimeError(f"diagnostic report failed: {result.stderr}")
    report = fixture.report("diagnostic", diagnostic=True)
    if (
        report["environment"]["memoryBytes"] is not None
        or "access denied" not in report["environmentErrors"]["memoryBytes"]
        or report["environment"]["architecture"] != "arm64"
    ):
        raise RuntimeError("incorrect diagnostic host identity")
    for reason in (
        "pinned environment differs for memoryBytes",
        "sample count differs",
        "result signature differs",
        "allocations budget exceeded",
        "p95Ns budget exceeded",
        "required performance workload is missing",
    ):
        if not any(
            reason in message and message in result.stdout for message in report["differences"]
        ):
            raise RuntimeError(f"diagnostic report omitted {reason}")

    fixture.reset()
    expect_failure(fixture.run(), "cannot identify memoryBytes")
    fixture.report("failed")
    fixture.row["p95_ns"] = "invalid"
    expect_failure(fixture.run("report"), "must be an unsigned integer")
    fixture.report("failed", diagnostic=True)
    invalid = fixture.root / "invalid.csv"
    invalid.write_bytes(b"\xff")
    expect_failure(
        fixture.run("report", "--benchmark-csv", str(invalid)), "cannot read benchmark CSV"
    )
    fixture.report("failed", diagnostic=True)
    (fixture.root / "cargo").unlink()
    expect_failure(fixture.run("report"), "aonw_local_runtime runtime benchmark failed")
    fixture.report("failed", diagnostic=True)


def main() -> None:
    with tempfile.TemporaryDirectory(prefix="aonw-engine-runtime-performance-") as directory:
        fixture = Fixture(Path(directory))
        check_measurements(fixture)
        check_policy(fixture)
        check_diagnostics(fixture)
    print("Engine runtime performance negative tests passed.")


if __name__ == "__main__":
    main()
