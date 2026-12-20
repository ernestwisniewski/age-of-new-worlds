#!/usr/bin/env python3
"""Run the browser checks against both Flutter targets in a staged test build."""

import argparse
from contextlib import ExitStack, contextmanager
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit


TARGETS = ("wasm", "js")
BROWSERS = {
    "safari": re.compile(r"Version/([0-9.]+) Safari/"),
    "ios-safari": re.compile(r"^(?!.*(?:CriOS|FxiOS|EdgiOS)/).*Version/([0-9.]+) Mobile/\S+ Safari/"),
    "firefox": re.compile(r"Firefox/([0-9.]+)"),
    "chrome": re.compile(r" Chrome/([0-9.]+) Safari/[0-9.]+$"),
}


def find_chrome():
    override = os.getenv("CHROME_EXECUTABLE")
    candidates = [override] if override else [
        "google-chrome", "google-chrome-stable", "chromium", "chromium-browser",
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
    ]
    for candidate in candidates:
        path = shutil.which(candidate)
        if path:
            return path
    raise ValueError("Install Chrome, set CHROME_EXECUTABLE or use --manual")


def js_bootstrap(directory):
    source = (directory / "flutter_bootstrap.js").read_bytes()
    marker = b"_flutter.loader.load();"
    if source.count(marker) != 1:
        raise ValueError("Expected one Flutter loader call in flutter_bootstrap.js")
    return source.replace(marker, (
        b"_flutter.buildConfig.builds = _flutter.buildConfig.builds.filter("
        b"b=>b.compileTarget==='dart2js');\n" + marker
    ))


def run_browser(chrome, origin, ready, timeout):
    with tempfile.TemporaryDirectory(prefix="aonw-chrome-") as profile:
        command = [
            chrome, "--headless", "--no-first-run", "--no-default-browser-check",
            f"--user-data-dir={profile}", f"{origin}/?report=1",
        ]
        with subprocess.Popen(command) as process:
            try:
                deadline = time.monotonic() + timeout
                while not ready.wait(0.25):
                    if process.poll() is not None:
                        raise RuntimeError(
                            f"Chrome exited before reporting ({process.returncode}). "
                            "Try --manual to open both test pages yourself."
                        )
                    if time.monotonic() >= deadline:
                        raise TimeoutError(f"No browser results after {timeout} seconds")
            finally:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()


@contextmanager
def serve(directory, target, completed=None):
    if target in BROWSERS:
        print(f"Testing the production loader in {target}", flush=True)
    else:
        print(f"Testing Flutter {target} with the Rust worker", flush=True)
    bootstrap = js_bootstrap(directory) if target == "js" else None
    ready = threading.Event()
    reports = []

    class Handler(SimpleHTTPRequestHandler):
        extensions_map = {
            **SimpleHTTPRequestHandler.extensions_map,
            ".wasm": "application/wasm",
            ".mjs": "text/javascript",
        }

        def __init__(self, *args):
            super().__init__(*args, directory=directory)

        def log_message(self, *args):
            pass

        def do_GET(self):
            if bootstrap is None or urlsplit(self.path).path != "/flutter_bootstrap.js":
                return super().do_GET()
            self.send_response(200)
            self.send_header("Content-Type", "text/javascript")
            self.send_header("Content-Length", str(len(bootstrap)))
            self.end_headers()
            self.wfile.write(bootstrap)

        def do_POST(self):
            if self.path != "/__results" or self.headers.get("Origin", origin) != origin:
                return self.send_error(403)
            try:
                size = int(self.headers.get("Content-Length", "0"))
                if not 0 < size <= 128 * 1024:
                    return self.send_error(413)
                self.connection.settimeout(10)
                report = self.rfile.read(size).decode("utf-8")
            except (ValueError, TimeoutError):
                return self.send_error(400)
            if target in BROWSERS:
                match = BROWSERS[target].search(self.headers.get("User-Agent", ""))
                if not match:
                    print(f"Ignored a report from another browser. Open the URL in {target}.",
                          flush=True)
                    return self.send_error(403)
                print(f"Browser: {target} {match[1]}", flush=True)
            reports.append(report)
            self.send_response(204)
            self.end_headers()
            ready.set()
            if completed is not None:
                with completed:
                    completed.notify()

    with ThreadingHTTPServer(("127.0.0.1", 0), Handler) as server:
        origin = f"http://127.0.0.1:{server.server_port}"
        thread = threading.Thread(target=server.serve_forever, args=(0.1,), daemon=True)
        thread.start()
        try:
            yield origin, ready, reports
        finally:
            server.shutdown()
            thread.join()


def validate(target, report, profile_map=False):
    status, _, details = report.partition("\n")
    if target in BROWSERS:
        # Keep the loader intact and allow only a known Flutter target.
        selected = status.partition(":")[2]
        if selected not in TARGETS:
            raise RuntimeError(f"Unknown Flutter target in {status!r}")
        target = selected
    print(f"Flutter {target}\n{details}", flush=True)
    if status != f"passed:{target}" or not details.strip():
        raise RuntimeError(f"Expected passed:{target}, received {status!r}")
    if profile_map and "Map profile complete" not in details.splitlines():
        raise RuntimeError("Missing map profile. Rebuild the test bundle and open the full URL.")


def run(directory, chrome, target, timeout):
    with serve(directory, target) as (origin, ready, reports):
        run_browser(chrome, origin, ready, timeout)
        validate(target, reports[0])


def run_manual(directory, timeout, browser=None, profile_map=False):
    query = "report=1&profile=1" if profile_map else "report=1"
    completed = threading.Condition()
    pending = {}

    def next_report():
        for target, (ready, _) in pending.items():
            if ready.is_set():
                return target

    with ExitStack() as servers:
        targets = (browser,) if browser else TARGETS
        if not browser:
            print("Run one URL at a time in the foreground, in either order.", flush=True)
        for target in targets:
            origin, ready, reports = servers.enter_context(serve(directory, target, completed))
            pending[target] = ready, reports
            print(f"Open {target}: {origin}/?{query}", flush=True)
        # A hidden tab can suspend animation frames. Give the next foreground
        # run its full timeout once either target has reported successfully.
        while pending:
            with completed:
                target = completed.wait_for(next_report, timeout)
            if target is None:
                missing = " or ".join(pending)
                raise TimeoutError(f"No {missing} report after {timeout} seconds. Check the printed URLs.")
            _, reports = pending.pop(target)
            validate(target, reports[0], profile_map)
            for name, (ready, _) in pending.items():
                if not ready.is_set():
                    print(f"Continue with the {name} URL.", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    manual = parser.add_mutually_exclusive_group()
    manual.add_argument("--browser", choices=BROWSERS,
                        help="print one URL for the named browser using the production loader")
    manual.add_argument("--manual", action="store_true",
                        help="print both local test URLs and wait for browser reports")
    parser.add_argument("--profile-map", action="store_true",
                        help="profile map gestures in a foreground tab with --browser or --manual")
    parser.add_argument("--timeout", type=int, default=120, help="seconds per target")
    options = parser.parse_args()
    if options.profile_map and not (options.manual or options.browser):
        parser.error("--profile-map requires --browser or --manual")
    try:
        if not (options.directory / "index.html").is_file():
            raise ValueError("Expected a web test bundle containing index.html")
        if options.manual or options.browser:
            run_manual(options.directory, options.timeout, options.browser, options.profile_map)
        else:
            executable = find_chrome()
            for mode in TARGETS:
                run(options.directory, executable, mode, options.timeout)
    except (OSError, ValueError, RuntimeError) as error:
        sys.exit(f"Browser check failed: {error}")
