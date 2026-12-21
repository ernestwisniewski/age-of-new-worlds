"""Exercise deployment probes against checked-in content without network access."""

from email.message import Message
import io
import os
from pathlib import Path
import unittest
from unittest.mock import patch

if __package__:
    from . import check_sites
else:
    import check_sites

check = check_sites.check

ROOT = Path(__file__).resolve().parents[1]
HOME = "https://game.example"
ENGINE = "https://engine.example"
DEMO = "https://demo.example"


class CheckSitesTest(unittest.TestCase):
    def setUp(self):
        env = patch.dict(os.environ, HOMEPAGE_HEALTH_URL=HOME + "/",
                         ENGINE_DOCS_HEALTH_URL=ENGINE, WEB_HEALTH_URL=DEMO)
        env.start()
        self.addCleanup(env.stop)
        opener = patch.object(check_sites, "build_opener")
        self.client = opener.start().return_value
        self.addCleanup(opener.stop)
        self.client.open.side_effect = self.response
        quiet = patch("sys.stdout", new=io.StringIO())
        quiet.start()
        self.addCleanup(quiet.stop)
        self.pages = {
            ENGINE + "/aonw_engine/": b"<title>aonw_engine - Rust</title>",
            HOME + "/api/stats": (
                b'{"schemaVersion":1,"totals":{},"activity":[],"outcomes":[],"turns":{}}'
            ),
            DEMO + "/": b'<script src="flutter_bootstrap.js"></script>',
            DEMO + "/flutter_bootstrap.js": b"_flutter.loader.load({});",
            DEMO + "/aonw_worker.js": b"engine.aonw_flutter_session_request()",
            DEMO + "/main.dart.js": b"(function() {})()",
            DEMO + "/main.dart.mjs": b"export function compile() {}",
            DEMO + "/main.dart.wasm": b"\0asm\x01\0\0\0wasm",
            DEMO + "/aonw_engine.wasm": b"\0asm\x01\0\0\0wasm",
        }
        for renderer in ("canvaskit", "chromium/canvaskit", "skwasm", "skwasm_heavy"):
            base = DEMO + "/canvaskit/" + renderer
            self.pages[base + ".js"] = b"export default function init() {}"
            self.pages[base + ".wasm"] = self.pages[DEMO + "/main.dart.wasm"]
        self.types = {
            "/": "text/html",
            ".js": "application/javascript",
            ".mjs": "text/javascript; charset=utf-8",
            ".wasm": "application/wasm",
        }
        for origin, site, pages in (
            (HOME, "homepage", ("/", "/privacy-policy", "/architecture", "/stats")),
            (ENGINE, "engine-docs", ("/", "/architecture")),
        ):
            for path in pages:
                html = ROOT / "deploy" / site / path.strip("/") / "index.html"
                self.pages[origin + path] = html.read_bytes()
            image = "assets/main_menu/background2.jpg"
            self.pages[origin + "/" + image] = (ROOT / image).read_bytes()[:16]

    def response(self, request, timeout):
        self.assertEqual(timeout, 5)
        if isinstance(request, str):
            response = io.BytesIO(self.pages[request])
            response.status = 200
            return response
        url = request.full_url
        ext = Path(request.selector).suffix or "/"
        body = self.pages[url]
        if ext == ".wasm":
            self.assertEqual(request.get_header("Range"), "bytes=0-8")
            body = body[:9]
        response = io.BytesIO(body)
        response.status = 206 if ext == ".wasm" else 200
        response.headers = Message()
        response.headers["Content-Type"] = self.types[ext]
        return response

    def test_probes_identify_themselves_to_the_proxy(self):
        for scope in ("sites", "web"):
            with self.subTest(scope=scope):
                self.client.addheaders = []
                check(scope)
                agent = dict(self.client.addheaders).get("User-Agent", "")
                self.assertTrue(agent.startswith("AgeOfNewWorlds-HealthCheck/"))

    def test_sites_and_demo_are_independent(self):
        check("sites")
        urls = [call.args[0] for call in self.client.open.call_args_list]
        self.assertCountEqual(urls, [url for url in self.pages if not url.startswith(DEMO)])
        self.client.open.reset_mock()
        check("web")
        urls = [call.args[0].full_url for call in self.client.open.call_args_list]
        self.assertCountEqual(urls, [url for url in self.pages if url.startswith(DEMO)])

    def test_web_rejects_mime_types_that_prevent_loading(self):
        for suffix in (".js", ".mjs", ".wasm"):
            with self.subTest(suffix=suffix), patch.dict(self.types, {suffix: "text/plain"}):
                with self.assertRaisesRegex(ValueError, "Content-Type"):
                    check("web")

    def test_rejects_fallback_and_malformed_stats(self):
        for scope, url, bad in (
            ("homepage", HOME + "/privacy-policy", self.pages[HOME + "/"]),
            ("architecture", HOME + "/architecture", self.pages[ENGINE + "/architecture"]),
            ("engine-docs", ENGINE + "/aonw_engine/", self.pages[ENGINE + "/"]),
            ("stats", HOME + "/api/stats", b'{"schemaVersion":1}'),
            ("stats", HOME + "/api/stats", b"not JSON"),
            ("web", DEMO + "/flutter_bootstrap.js", self.pages[DEMO + "/"]),
            ("web", DEMO + "/aonw_worker.js", b"unrelatedScript();"),
            ("web", DEMO + "/main.dart.js", self.pages[DEMO + "/"]),
            ("web", DEMO + "/main.dart.wasm", b"\0asm\x01\0\0\0"),
            ("web", DEMO + "/aonw_engine.wasm", self.pages[DEMO + "/"]),
            ("web", DEMO + "/canvaskit/canvaskit.js", self.pages[DEMO + "/"]),
            ("web", DEMO + "/canvaskit/chromium/canvaskit.wasm", b"broken"),
            ("web", DEMO + "/canvaskit/skwasm.js", b"  <html>fallback</html>"),
            ("web", DEMO + "/canvaskit/skwasm_heavy.wasm", self.pages[DEMO + "/"]),
        ):
            with self.subTest(url=url), patch.dict(self.pages, {url: bad}):
                with self.assertRaises(ValueError):
                    check(scope)

    def test_does_not_follow_redirects(self):
        self.assertIsNone(check_sites.NoRedirect().redirect_request(None, None, 302, "", {}, HOME))


if __name__ == "__main__":
    unittest.main()
