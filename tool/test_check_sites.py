"""Exercise deployment probes against checked-in content without network access."""

import io
import os
from pathlib import Path
import unittest
from unittest.mock import patch

from check_sites import NoRedirect, check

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
        opener = patch("check_sites.build_opener")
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

    def response(self, url, timeout):
        self.assertEqual(timeout, 5)
        response = io.BytesIO(self.pages[url])
        response.status = 200
        return response

    def test_sites_and_demo_are_independent(self):
        check("sites")
        urls = [call.args[0] for call in self.client.open.call_args_list]
        self.assertCountEqual(urls, [url for url in self.pages if not url.startswith(DEMO)])
        self.client.open.reset_mock()
        check("web")
        self.assertEqual(self.client.open.call_count, 2)

    def test_rejects_fallback_and_malformed_stats(self):
        for scope, url, bad in (
            ("homepage", HOME + "/privacy-policy", self.pages[HOME + "/"]),
            ("architecture", HOME + "/architecture", self.pages[ENGINE + "/architecture"]),
            ("engine-docs", ENGINE + "/aonw_engine/", self.pages[ENGINE + "/"]),
            ("stats", HOME + "/api/stats", b'{"schemaVersion":1}'),
            ("stats", HOME + "/api/stats", b"not JSON"),
            ("web", DEMO + "/flutter_bootstrap.js", self.pages[DEMO + "/"]),
        ):
            with self.subTest(url=url), patch.dict(self.pages, {url: bad}):
                with self.assertRaises(ValueError):
                    check(scope)

    def test_does_not_follow_redirects(self):
        self.assertIsNone(NoRedirect().redirect_request(None, None, 302, "", {}, HOME))


if __name__ == "__main__":
    unittest.main()
