"""Fail before building a macOS client that would reject its own API origin."""
import ipaddress
import re
import sys
from urllib.parse import urlsplit


def check(origin, build_number):
    url = urlsplit(origin)
    host = url.hostname
    if (url.scheme != "https" or not host or url.username is not None
            or url.path not in ("", "/") or "?" in origin or "#" in origin
            or url.port == 0 or any(c.isspace() for c in origin)):
        raise ValueError("FLUTTER_CLIENT_API_BASE_URL must be an HTTPS origin")
    try:
        loopback = ipaddress.ip_address(host).is_loopback
    except ValueError:
        loopback = host.rstrip(".") == "localhost"
    if loopback:
        raise ValueError("Release API must not be a loopback address")
    if not re.fullmatch(r"[1-9][0-9]*", build_number):
        raise ValueError("FLUTTER_CLIENT_BUILD_NUMBER must be a positive integer")


if __name__ == "__main__":
    try:
        check(*sys.argv[1:])
    except ValueError as error:
        sys.exit(str(error))
