#!/usr/bin/env python3
"""Verify public AoNW routes and distinguish real content from fallback pages."""

import argparse
import json
import os
import sys
from http.client import HTTPException
from urllib.request import HTTPRedirectHandler, Request, build_opener

if __package__:
    from .build_web import WASM_HEADER
else:
    from build_web import WASM_HEADER


JAVASCRIPT = ("text/javascript", "application/javascript")
WASM = ("application/wasm",)
# Probe the first few bytes even when a server ignores Range and returns 200.
WEB_ARTIFACTS = {
    "index.html": (("text/html",), 4096, b'src="flutter_bootstrap.js"'),
    "flutter_bootstrap.js": (JAVASCRIPT, 32768, b"_flutter.loader"),
    "aonw_worker.js": (JAVASCRIPT, 4096, b"aonw_flutter_session_request"),
    "main.dart.js": (JAVASCRIPT, 256, b""),
    "main.dart.mjs": (JAVASCRIPT, 256, b""),
    "main.dart.wasm": (WASM, 9, WASM_HEADER),
    "aonw_engine.wasm": (WASM, 9, WASM_HEADER),
}


def check_web_content(name, stream):
    types, size, marker = WEB_ARTIFACTS[name]
    body = stream.read(size)
    if types == WASM:
        valid = len(body) == size and body.startswith(marker)
    else:
        valid = body.strip() and marker in body
        if types == JAVASCRIPT and body.lstrip().startswith(b"<"):
            valid = False
    if not valid:
        raise ValueError(f"Invalid web artifact: {name}")


def check_web(client):
    demo = os.getenv("WEB_HEALTH_URL", "https://demo.aonw.net/").rstrip("/")
    for name, (types, size, _) in WEB_ARTIFACTS.items():
        url = demo + "/" + ("" if name == "index.html" else name)
        print(f"Checking {url}", flush=True)
        request = Request(url, headers={"Range": f"bytes=0-{size - 1}"})
        with client.open(request, timeout=5) as response:
            if response.status not in (200, 206):
                raise ValueError(f"Unexpected response from {url}")
            mime = response.headers.get_content_type()
            if mime not in types:
                raise ValueError(f"Unexpected Content-Type {mime} for {url}")
            check_web_content(name, response)


class NoRedirect(HTTPRedirectHandler):
    # A staging origin redirecting to the old production server is not healthy.
    def redirect_request(self, *args):
        return None


def valid_jpeg(body):
    return body.startswith(b"\xff\xd8\xff")


def valid_stats(body):
    stats = json.loads(body)
    return (
        isinstance(stats, dict) and type(stats.get("schemaVersion")) is int
        and stats["schemaVersion"] == 1
        and isinstance(stats.get("totals"), dict)
        and isinstance(stats.get("activity"), list)
        and isinstance(stats.get("outcomes"), list)
        and isinstance(stats.get("turns"), dict)
    )


def routes(scope):
    home = os.getenv("HOMEPAGE_HEALTH_URL", "https://aonw.net/").rstrip("/")
    engine = os.getenv("ENGINE_DOCS_HEALTH_URL", "https://engine.aonw.net/").rstrip("/")
    background = "/assets/main_menu/background2.jpg"
    if scope in ("sites", "homepage"):
        yield home + "/", b"<title>Age of New Worlds</title>"
        yield home + background, valid_jpeg
        yield home + "/privacy-policy", b"<title>Privacy Policy | Age of New Worlds</title>"
    if scope in ("sites", "architecture"):
        yield home + "/architecture", (
            b'http-equiv="refresh" content="0; url=https://engine.aonw.net/architecture"'
        )
    if scope in ("sites", "stats"):
        yield home + "/stats", b'data-page="multiplayer-stats"'
        yield home + "/api/stats", valid_stats
    if scope in ("sites", "engine-docs", "architecture"):
        yield engine + "/architecture", b'data-page="engine-architecture"'
    if scope in ("sites", "engine-docs"):
        yield engine + "/", b'data-page="engine-docs-home"'
        yield engine + background, valid_jpeg
        yield engine + "/aonw_engine/", b"<title>aonw_engine - Rust</title>"


def check(scope):
    client = build_opener(NoRedirect)
    if scope == "web":
        return check_web(client)
    for url, expected in routes(scope):
        print(f"Checking {url}", flush=True)
        with client.open(url, timeout=5) as response:
            body = response.read(256 * 1024)
            valid = expected(body) if callable(expected) else expected in body
            if response.status != 200 or not valid:
                raise ValueError(f"Unexpected response from {url}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scope", nargs="?", default="sites", choices=(
        "sites", "homepage", "architecture", "stats", "engine-docs", "web",
    ))
    try:
        check(parser.parse_args().scope)
    except (OSError, HTTPException, ValueError) as error:
        sys.exit(f"Site check failed: {error}")
