#!/usr/bin/env python3
"""Verify a freshly built macOS client and exercise its packaged Rust engine."""

from __future__ import annotations

import argparse
import ctypes
import json
from pathlib import Path
import platform
import plistlib
import re
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]
STARTER = "aonw2_starter"
UNIT = "preview-commander"
ACTOR = "preview-player"
START = {"col": 2, "row": 1}
TARGET = {"col": 2, "row": 2}


def require(condition, message: str) -> None:
    if not condition:
        raise RuntimeError(message)


def verify_bundle(app: Path, build_number: str) -> tuple[Path, Path]:
    subprocess.run(["codesign", "--verify", "--deep", "--strict", app], check=True)
    signed = plistlib.loads(subprocess.check_output(
        ["codesign", "-d", "--entitlements", "-", "--xml", app]
    ))
    require(not signed.get("com.apple.security.get-task-allow"), "Release allows debugging")
    expected = ROOT / "clients/aonw_flutter/macos/Runner/Release.entitlements"
    for key, value in plistlib.loads(expected.read_bytes()).items():
        require(signed.get(key) == value, f"Unexpected signed entitlement for {key}")

    contents = app / "Contents"
    info = plistlib.loads((contents / "Info.plist").read_bytes())
    require(info["CFBundleIdentifier"] == "com.aonw.aonwFlutter", "Wrong bundle identifier")
    require(info["CFBundleVersion"] == build_number, "Unexpected bundle build number")
    require(info.get("FLTEnableImpeller") is True, "Impeller is disabled")
    require(platform.machine() == "arm64", "Use arm64 Python to load the Rust adapter")
    frameworks = contents / "Frameworks"
    dart = frameworks / "App.framework"
    adapter = frameworks / "aonw_flutter.framework" / "aonw_flutter"
    runner = contents / "MacOS" / info["CFBundleExecutable"]
    for binary in (runner, dart / "App", adapter):
        archs = subprocess.check_output(["lipo", "-archs", binary], text=True).split()
        require(archs == ["arm64"], f"Expected arm64 only in {binary}, got {archs}")
    return adapter.resolve(), dart / "Resources" / "flutter_assets" / "assets"


def client_identity() -> tuple[int, str]:
    # The client owns the expected API and build identity across engine upgrades.
    source = ROOT / "packages/aonw_engine_client/lib/src/native_identity.dart"
    dart = source.read_text(encoding="utf-8")
    api = re.search(r"\bconst aonwClientApiVersion\s*=\s*(\d+);", dart)
    build = re.search(r"\bconst aonwExpectedNativeBuildIdentity\s*=\s*'([^']+)';", dart)
    require(api and build, f"Cannot read engine identity from {source}")
    return int(api[1]), build[1]


def verify_session(adapter: Path, assets: Path) -> None:
    api, expected_build = client_identity()
    native = ctypes.CDLL(str(adapter))

    def bind(name, result, *args):
        function = getattr(native, "aonw_flutter_" + name)
        function.argtypes, function.restype = list(args), result
        return function

    ptr, size = ctypes.c_void_p, ctypes.c_size_t
    require(bind("is_available", ctypes.c_uint8)() == 1, "Packaged engine is unavailable")
    version = bind("client_api_version", ctypes.c_uint16)()
    count = bind("build_identity_len", size)()
    identity = bind("build_identity_data", ptr)()
    require(identity and 0 < count < 4096, "Invalid engine identity buffer")
    build = ctypes.string_at(identity, count).decode()
    require((version, build) == (api, expected_build), "Packaged engine and client disagree")

    new = bind("session_new", ptr)
    free = bind("session_free", None, ptr)
    dispatch = bind("session_request", ptr, ptr, ctypes.c_char_p, size)
    data = bind("response_data", ptr, ptr)
    length = bind("response_len", size, ptr)
    release = bind("response_free", None, ptr)
    session = new()
    require(session, "Could not create session")

    def request(kind, expected, **fields):
        document = {"apiVersion": api, "request": {"type": kind, **fields}}
        payload = json.dumps(document).encode()
        response = dispatch(session, payload, len(payload))
        require(response, f"{kind} returned a null handle")
        try:
            address, count = data(response), length(response)
            require(address and 0 < count <= 16 * 1024 * 1024, f"{kind} invalid response")
            decoded = json.loads(ctypes.string_at(address, count))
        finally:
            release(response)
        require(decoded["apiVersion"] == api, f"{kind} API version changed")
        outcome = decoded["outcome"]
        require(outcome["status"] == "success", f"{kind} failed: {outcome.get('error')}")
        result = outcome["response"]
        require(result["type"] == expected, f"Unexpected {kind} response")
        return result

    try:
        verify_starter(request, assets)
        request("closeSession", "sessionClosed")
    finally:
        free(session)
    print(f"Packaged {build} API {api} passed Starter movement and stale command checks.")


def verify_starter(request, assets: Path) -> None:
    fixture = ROOT / "tests/fixtures/maps" / STARTER / "map_view_identity.json"
    expected = json.loads(fixture.read_text(encoding="utf-8"))
    document = (assets / "maps" / STARTER / "map.json").read_text(encoding="utf-8")
    scenario = (assets / "scenarios" / (STARTER + ".json")).read_text(encoding="utf-8")
    stamp = request(
        "openSession", "sessionOpened", mapDocument=document,
        scenarioDocument=scenario, actorPlayerId=ACTOR,
    )["stamp"]
    require(stamp["revision"] == 0 and stamp["mapHash"] == expected["contentHash"],
            "Unexpected initial revision or Starter map")

    def snapshot(stamp, position):
        view = request("snapshot", "snapshot")["snapshot"]
        require(view["stamp"] == stamp, "Snapshot stamp differs from the last command")
        unit, = view["units"]
        require((unit["id"], unit["ownerPlayerId"], unit["coordinate"]) ==
                (UNIT, ACTOR, position), "Unexpected Starter unit or position")
        return view

    def move(to):
        return request("dispatch", "command", command={
            "type": "moveUnit", "expectedRevision": 0, "unitId": UNIT, "target": to,
        })["result"]

    snapshot(stamp, START)
    moved = move(TARGET)
    require(moved["outcome"]["status"] == "accepted", f"Move failed: {moved['outcome']}")
    stamp = moved["stamp"]
    require(stamp["revision"] == 1, "Move did not advance to revision 1")
    require(len(moved["events"]) == 1 and moved["events"][0]["unitId"] == UNIT
            and moved["events"][0]["to"] == TARGET
            and moved["evidence"]["steps"][-1]["coordinate"] == TARGET,
            "Movement event or execution evidence does not match the target")
    after = snapshot(stamp, TARGET)
    stale = move(START)
    require(stale["outcome"] == {"status": "rejected", "code": "stale_revision"},
            "Stale move was not rejected by revision")
    require(stale["stamp"] == stamp and not stale["events"] and snapshot(stamp, TARGET) == after,
            "Stale move changed the snapshot or produced events")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path, help="Local .app built from this checkout")
    parser.add_argument("--build-number", required=True)
    args = parser.parse_args()
    adapter, assets = verify_bundle(args.app.resolve(), args.build_number)
    verify_session(adapter, assets)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, subprocess.CalledProcessError, ValueError, KeyError) as error:
        sys.exit(f"macOS bundle verification failed: {error}")
