#!/usr/bin/env python3
"""Verify public AoNW routes and distinguish real content from fallback pages."""

import argparse
import json
import os
import sys
from http.client import HTTPException
from urllib.request import HTTPRedirectHandler, Request, build_opener

if __package__:
    from .web_artifacts import WEB_ARTIFACTS, check_web_content
else:
    from web_artifacts import WEB_ARTIFACTS, check_web_content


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
    # Cloudflare rejects the default Python-urllib identity on the public hosts.
    client.addheaders = [("User-Agent", "AgeOfNewWorlds-HealthCheck/1.0 (+https://aonw.net/)")]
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
