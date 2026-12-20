#!/usr/bin/env python3
"""Stage a self-contained Flutter build with its matching Rust Wasm worker."""

import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

if __package__:
    from .web_artifacts import WEB_ARTIFACTS, check_web_content, check_web_file
else:
    from web_artifacts import WEB_ARTIFACTS, check_web_content, check_web_file


ROOT = Path(__file__).resolve().parents[1]


def build(client, engine, flutter, test):
    with engine.open("rb") as stream:
        check_web_content("aonw_engine.wasm", stream)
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
        if (stage / "aonw_worker.js").read_bytes() != worker:
            raise ValueError("Flutter did not copy the expected worker")
        shutil.copyfile(engine, stage / "aonw_engine.wasm")
        for name in WEB_ARTIFACTS:
            check_web_file(stage, name)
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
