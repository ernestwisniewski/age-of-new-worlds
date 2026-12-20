"""Startup artifacts shared by local staging, upload and HTTP checks."""

WASM_HEADER = b"\0asm\x01\0\0\0"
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
# The production Flutter loader selects these local modules by browser capabilities.
for renderer in ("canvaskit", "chromium/canvaskit", "skwasm", "skwasm_heavy"):
    WEB_ARTIFACTS[f"canvaskit/{renderer}.js"] = (JAVASCRIPT, 256, b"")
    WEB_ARTIFACTS[f"canvaskit/{renderer}.wasm"] = (WASM, 9, WASM_HEADER)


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


def check_web_file(root, name):
    path = root / name
    if not path.is_file() or not path.stat().st_size:
        raise ValueError(f"Missing or empty file: {path}")
    if path.is_symlink() or path.resolve() != root.resolve() / name:
        raise ValueError(f"Web artifact must be a regular file: {name}")
    with path.open("rb") as stream:
        check_web_content(name, stream)
