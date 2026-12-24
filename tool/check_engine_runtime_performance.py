#!/usr/bin/env python3
"""Report engine runtime measurements or enforce the pinned-device policy."""

from __future__ import annotations

import argparse
import re
import sys
from collections.abc import Iterator
from pathlib import Path
from typing import Any

from check_engine_performance import (
    COLUMNS,
    RUNTIME_HEADER,
    PerformanceFailure,
    benchmark_csv,
    load_baseline,
    parse_csv,
    read_json,
    run,
    strict_object,
    write_json,
)


POLICY_KEYS = {
    "schemaVersion",
    "owner",
    "reviewedDate",
    "environment",
    "measurement",
    "budgets",
}
ENVIRONMENT_PROBES = {
    "memoryBytes": ["sysctl", "-n", "hw.memsize"],
    "operatingSystem": ["sw_vers", "-productName"],
    "operatingSystemVersion": ["sw_vers", "-productVersion"],
    "architecture": ["uname", "-m"],
    "hardwareModel": ["sysctl", "-n", "hw.model"],
    "processor": ["sysctl", "-n", "machdep.cpu.brand_string"],
    "rustc": ["rustc", "--version"],
    "cargo": ["cargo", "--version"],
}
ENVIRONMENT_KEYS = set(ENVIRONMENT_PROBES)
MEASUREMENT_KEYS = {
    "benchmark",
    "profile",
    "threads",
    "warmupIterations",
    "sampleIterations",
    "setup",
}
BUDGET_KEYS = {
    "maxP95Ns",
    "maxAllocations",
    "maxAllocatedBytes",
    "maxPayloadBytes",
}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["report", "check", "validate-policy"])
    parser.add_argument(
        "--repo-root", type=Path, default=Path(__file__).resolve().parent.parent
    )
    parser.add_argument(
        "--policy",
        type=Path,
        default=Path("engine/quality/runtime_performance_policy.json"),
    )
    parser.add_argument(
        "--report",
        type=Path,
        default=Path("/tmp/aonw-engine-runtime-performance.json"),
    )
    parser.add_argument("--benchmark-csv", type=Path)
    parser.add_argument("--environment-json", type=Path)
    args = parser.parse_args()
    if args.mode != "report" and (args.benchmark_csv or args.environment_json):
        parser.error("--benchmark-csv and --environment-json are only allowed in report mode")
    return args


def parse_measurements(source: str) -> dict[str, dict[str, Any]]:
    stable, timings = parse_csv(source, "runtime", RUNTIME_HEADER)
    measurements = {}
    for key, values in stable.items():
        row = dict(zip(COLUMNS, values))
        measurements[key.removeprefix("runtime/")] = {
            "iterations": row["minimumIterations"],
            "allocations": row["maxAllocations"],
            "reallocations": row["maxReallocations"],
            "allocatedBytes": row["maxAllocatedBytes"],
            "payloadBytes": row["maxPayloadBytes"],
            "signature": row["signature"],
            **timings[key],
        }
    return measurements


def load_environment(
    path: Path | None, repo_root: Path, *, diagnostic: bool
) -> tuple[dict[str, Any], dict[str, str]]:
    if path is not None:
        resolved = path if path.is_absolute() else repo_root / path
        fixture = read_json(resolved, "environment fixture")
        return strict_object(fixture, "environment fixture", ENVIRONMENT_KEYS), {}

    environment: dict[str, Any] = {}
    errors: dict[str, str] = {}
    for field, command in ENVIRONMENT_PROBES.items():
        try:
            value = run(command, " ".join(command), repo_root / "engine")
            if not value:
                raise PerformanceFailure(f"empty value for {field}")
            environment[field] = int(value) if field == "memoryBytes" else value
        except (PerformanceFailure, ValueError) as error:
            if not diagnostic:
                raise PerformanceFailure(f"cannot identify {field}: {error}") from error
            environment[field] = None
            errors[field] = str(error)
    return environment, errors


def load_policy(path: Path) -> dict[str, Any]:
    policy = strict_object(read_json(path, "performance policy"), "policy", POLICY_KEYS)
    if policy["schemaVersion"] != 2 or policy["owner"] != "engine-runtime":
        raise PerformanceFailure("performance policy identity differs")
    reviewed_date = policy["reviewedDate"]
    if not isinstance(reviewed_date, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", reviewed_date):
        raise PerformanceFailure("performance policy reviewedDate differs")
    strict_object(policy["environment"], "policy.environment", ENVIRONMENT_KEYS)
    measurement = strict_object(
        policy["measurement"], "policy.measurement", MEASUREMENT_KEYS
    )
    if measurement != {
        "benchmark": "aonw_local_runtime/runtime",
        "profile": "bench",
        "threads": 1,
        "warmupIterations": 3,
        "sampleIterations": 20,
        "setup": "outside",
    }:
        raise PerformanceFailure("performance measurement contract differs")
    budgets = policy["budgets"]
    if (
        not isinstance(budgets, dict)
        or not budgets
        or list(budgets) != sorted(budgets, key=workload_sort_key)
    ):
        raise PerformanceFailure("performance budgets must be non-empty and sorted")
    for key, budget in budgets.items():
        if re.fullmatch(r"[a-z][a-z0-9_]*/\d+/\d+", key) is None:
            raise PerformanceFailure(f"invalid performance workload key: {key}")
        values = strict_object(budget, f"budget {key}", BUDGET_KEYS)
        for field in BUDGET_KEYS:
            if type(values[field]) is not int or values[field] < 0:
                raise PerformanceFailure(f"budget {key}.{field} must be non-negative")
        if values["maxP95Ns"] == 0:
            raise PerformanceFailure(f"budget {key}.maxP95Ns must be positive")
    return policy


def workload_sort_key(key: str) -> tuple[str, int, int]:
    parts = key.rsplit("/", 2)
    if len(parts) != 3 or not parts[1].isdigit() or not parts[2].isdigit():
        return (key, -1, -1)
    return (parts[0], int(parts[1]), int(parts[2]))


def load_signatures(
    repo_root: Path, policy: dict[str, Any]
) -> tuple[str, dict[str, str]]:
    baseline = load_baseline(repo_root / "engine/quality/performance_baseline.json")
    provenance = baseline["provenance"]
    for field in ("rustc", "cargo"):
        if provenance[field] != policy["environment"][field]:
            raise PerformanceFailure(f"performance baseline differs for {field}")
    signatures = {}
    for key in policy["budgets"]:
        row = baseline["ceilings"].get(f"runtime/{key}")
        if row is None:
            raise PerformanceFailure(f"runtime/{key} is missing from performance baseline")
        minimum = row[COLUMNS.index("minimumIterations")]
        if minimum > policy["measurement"]["sampleIterations"]:
            raise PerformanceFailure(f"baseline minimum exceeds sample count for {key}")
        signatures[key] = row[COLUMNS.index("signature")]
    return provenance["reviewedDate"], signatures


def environment_differences(
    policy: dict[str, Any], environment: dict[str, Any]
) -> Iterator[str]:
    for field in sorted(ENVIRONMENT_KEYS):
        expected = policy["environment"][field]
        if environment[field] != expected:
            yield (
                f"pinned environment differs for {field}: "
                f"{environment[field]!r} != {expected!r}"
            )


def measurement_differences(
    policy: dict[str, Any], signatures: dict[str, str], measurements: dict[str, Any]
) -> Iterator[str]:
    iterations = policy["measurement"]["sampleIterations"]
    for key, budget in policy["budgets"].items():
        observed = measurements.get(key)
        if observed is None:
            yield f"required performance workload is missing: {key}"
            continue
        if observed["iterations"] != iterations:
            yield f"sample count differs for {key}: {observed['iterations']} != {iterations}"
        if observed["signature"] != signatures[key]:
            yield (
                f"result signature differs for {key}: "
                f"{observed['signature']} != {signatures[key]}"
            )
        comparisons = {
            "p95Ns": "maxP95Ns",
            "allocations": "maxAllocations",
            "allocatedBytes": "maxAllocatedBytes",
            "payloadBytes": "maxPayloadBytes",
        }
        for observed_field, budget_field in comparisons.items():
            if observed[observed_field] > budget[budget_field]:
                yield (
                    f"{observed_field} budget exceeded for {key}: "
                    f"{observed[observed_field]} > {budget[budget_field]}"
                )


def main() -> None:
    args = parse_args()
    repo_root = args.repo_root.resolve()
    diagnostic = args.mode == "report"
    report_path = repo_root / args.report
    differences: list[str] = []
    report: dict[str, Any] = {
        "status": "failed",
        "diagnosticOnly": diagnostic,
        "workloads": {},
        "differences": differences,
    }
    try:
        policy = load_policy(repo_root / args.policy)
        reviewed_date, signatures = load_signatures(repo_root, policy)
        if args.mode == "validate-policy":
            print(f"Validated {len(signatures)} runtime budgets against the portable baseline.")
            return

        report["measurement"] = policy["measurement"]
        report["reviewedDate"] = policy["reviewedDate"]
        report["baselineReviewedDate"] = reviewed_date
        environment, errors = load_environment(
            args.environment_json, repo_root, diagnostic=diagnostic
        )
        report["environment"] = environment
        report["environmentErrors"] = errors
        differences.extend(environment_differences(policy, environment))
        if diagnostic or not differences:
            source = benchmark_csv(
                repo_root, "aonw_local_runtime", "runtime", args.benchmark_csv
            )
            rows = parse_measurements(source)
            report["workloads"] = {key: rows[key] for key in signatures if key in rows}
            differences.extend(measurement_differences(policy, signatures, rows))
    except PerformanceFailure as error:
        if args.mode != "validate-policy":
            differences.append(str(error))
            write_json(report_path, report)
        raise

    if diagnostic:
        report["status"] = "diagnostic"
    elif not differences:
        report["status"] = "passed"
    write_json(report_path, report)
    if diagnostic:
        print(f"Wrote diagnostic runtime report to {report_path}. No release check performed.")
        for field, error in errors.items():
            print(f"Unavailable {field}: {error}")
        for difference in differences:
            print(difference)
    elif differences:
        raise PerformanceFailure("\n".join(differences))
    else:
        print(
            "Engine runtime performance check passed: "
            f"{len(signatures)} workloads on {environment['hardwareModel']}."
        )


if __name__ == "__main__":
    try:
        main()
    except PerformanceFailure as error:
        print(f"Engine runtime performance check failed: {error}", file=sys.stderr)
        raise SystemExit(1) from error
