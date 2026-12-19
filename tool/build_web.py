#!/usr/bin/env python3
"""Stage a self-contained Flutter build with its matching Rust Wasm worker."""

import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
WASM_HEADER = b"\0asm\x01\0\0\0"


def check_module(path):
    with path.open("rb") as stream:
        if stream.read(8) != WASM_HEADER or not stream.read(1):
            raise ValueError(f"Invalid WebAssembly module: {path}")


def build(client, engine, flutter, test):
    check_module(engine)
    worker = (client / "web/aonw_worker.js").read_bytes()
    version = hashlib.sha256(worker)
    version.update(engine.read_bytes())
    entry = "test_live/web/browser.dart" if test else "lib/main.dart"
    output = ROOT / "build" / ("web-test" if test else "web")
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.is_symlink() or (output.exists() and not output.is_dir()):
        raise ValueError(f"Expected a local build directory at {output}")

    # Keep the last complete bundle if Flutter exits early or omits a target.
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        stage = Path(temp) / "site"
        subprocess.run([
            flutter, "build", "web", "--release", "--wasm", "--no-pub",
            "--no-web-resources-cdn", f"--output={stage}", f"--target={entry}",
            f"--dart-define=AONW_WEB_ENGINE_VERSION={version.hexdigest()[:20]}",
        ], cwd=client, check=True)
        for name in ("index.html", "flutter_bootstrap.js", "main.dart.js", "main.dart.mjs"):
            if not (stage / name).stat().st_size:
                raise ValueError(f"Empty build artifact: {name}")
        check_module(stage / "main.dart.wasm")
        if (stage / "aonw_worker.js").read_bytes() != worker:
            raise ValueError("Flutter did not copy the expected worker")
        shutil.copyfile(engine, stage / "aonw_engine.wasm")
        previous = Path(temp) / "previous"
        if output.exists():
            output.rename(previous)
        try:
            stage.rename(output)
        except OSError:
            if previous.exists():
                previous.rename(output)
            raise
    print(f"Built {entry} in {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--client", required=True, type=Path)
    parser.add_argument("--engine", required=True, type=Path)
    parser.add_argument("--flutter", default="flutter")
    parser.add_argument("--test", action="store_true")
    args = parser.parse_args()
    try:
        build(args.client, args.engine, args.flutter, args.test)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"Web build failed: {error}")
