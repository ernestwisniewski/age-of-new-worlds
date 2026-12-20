"""Exercise the browser runner against loopback fixtures, without Chrome."""

from contextlib import nullcontext
from http.client import HTTPConnection
from pathlib import Path
import subprocess
import sys
import tempfile
from threading import Event
import unittest
from unittest.mock import patch
from urllib.parse import urlsplit

if __package__:
    from . import test_web
else:
    import test_web


class BrowserRunnerTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.directory = Path(temp.name)
        (self.directory / "index.html").write_bytes(b"test")
        self.loader = self.directory / "flutter_bootstrap.js"
        self.loader.write_bytes(b"_flutter.loader.load();")

    def request(self, origin, path, body=None, sender=None, user_agent=None):
        endpoint = urlsplit(origin)
        self.assertEqual(endpoint.hostname, "127.0.0.1")
        client = HTTPConnection(endpoint.hostname, endpoint.port, timeout=3)
        try:
            headers = {"Origin": sender or origin}
            if user_agent:
                headers["User-Agent"] = user_agent
            client.request("GET" if body is None else "POST", path, body=body, headers=headers)
            response = client.getresponse()
            return response.status, response.read()
        finally:
            client.close()

    def test_manual_both_live_origins_accept_results_in_reverse_order(self):
        command = [sys.executable, "-B", test_web.__file__, str(self.directory),
                   "--manual", "--timeout", "8"]
        with subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True) as process:
            try:
                origins = {}
                for line in process.stdout:
                    if line.startswith("Open "):
                        label, url = line.strip().split(": ", 1)
                        self.assertTrue(url.endswith("/?report=1"))
                        origins[label[5:]] = url.removesuffix("/?report=1")
                    if len(origins) == 2:
                        break
                self.assertEqual(set(origins), {"wasm", "js"})
                self.assertNotEqual(origins["js"], origins["wasm"])
                for target in ("js", "wasm"):
                    origin = origins[target]
                    status, loader = self.request(origin, "/flutter_bootstrap.js")
                    self.assertEqual(status, 200)
                    self.assertEqual(b"dart2js" in loader, target == "js")
                    report = f"passed:{target}\nPassed 1 of 1"
                    self.assertEqual(self.request(origin, "/__results", report)[0], 204)
                output, _ = process.communicate(timeout=4)
                self.assertEqual(process.returncode, 0, output)
                self.assertEqual(output.count("Passed 1 of 1"), 2)
                self.assertEqual(self.loader.read_bytes(), b"_flutter.loader.load();")
            finally:
                if process.poll() is None:
                    process.kill()

    def test_manual_profiles_get_a_full_timeout_in_either_order(self):
        for order in (("wasm", "js"), ("js", "wasm")):
            ready = {}
            waits = []

            def finish_next(timeout):
                # Simulate one foreground tab finishing per wait, without sleeping.
                ready[order[len(waits)]].set()
                waits.append(timeout)

            def serve(directory, target, completed):
                completed.wait = finish_next
                ready[target] = Event()
                report = f"passed:{target}\nMap profile complete"
                return nullcontext((f"http://{target}", ready[target], [report]))

            with self.subTest(order=order), patch.object(test_web, "serve", serve), \
                    patch("builtins.print") as output:
                test_web.run_manual(self.directory, 120, profile_map=True)
                self.assertEqual(waits, [120, 120])
                output.assert_any_call(f"Continue with the {order[1]} URL.", flush=True)

    def test_named_browser_keeps_production_loader_and_rejects_other_browsers(self):
        agents = {
            "safari": "Mozilla/5.0 AppleWebKit/605.1.15 Version/26.6.2 Safari/605.1.15",
            "ios-safari": "Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 Version/27.0 Mobile/15E148 Safari/604.1",
            "firefox": "Mozilla/5.0 Gecko/20100101 Firefox/162.0",
            "chrome": "Mozilla/5.0 AppleWebKit/537.36 Chrome/159.0.0.0 Safari/537.36",
            "ios-chrome": "Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 CriOS/159.0 Mobile/15E148 Safari/604.1",
            "ios-firefox": "Mozilla/5.0 (iPhone) FxiOS/162.0 Version/27.0 Mobile/15E148 Safari/605.1.15",
            "edge": "Mozilla/5.0 Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0",
        }
        for browser in test_web.BROWSERS:
            with self.subTest(browser=browser), patch("builtins.print"):
                with test_web.serve(self.directory, browser) as (origin, ready, reports):
                    self.assertEqual(self.request(origin, "/flutter_bootstrap.js"),
                                     (200, self.loader.read_bytes()))
                    report = "passed:js\nPassed 13 of 13"
                    for name, agent in agents.items():
                        if name != browser:
                            status, _ = self.request(origin, "/__results", report,
                                                     user_agent=agent)
                            self.assertEqual(status, 403)
                            self.assertFalse(ready.is_set())
                    status, _ = self.request(origin, "/__results", report,
                                             user_agent=agents[browser])
                    self.assertEqual(status, 204)
                    self.assertTrue(ready.wait(2))
                    self.assertEqual(reports, [report])
                    test_web.validate(browser, reports[0])

    def test_map_profile_requires_completion_in_each_requested_target(self):
        with patch("builtins.print"):
            for target in ("ios-safari", "wasm", "js"):
                mode = "js" if target == "ios-safari" else target
                report = f"passed:{mode}\nPassed 13 of 13"
                for suffix in ("", "\nMap profile complete?"):
                    with self.subTest(target=target, suffix=suffix), self.assertRaisesRegex(
                            RuntimeError, "Missing map profile"):
                        test_web.validate(target, report + suffix, profile_map=True)
                test_web.validate(target, report + "\nMap profile complete", profile_map=True)

    def test_profile_urls_keep_reporting_and_enable_foreground_workload(self):
        for browser, count in (("ios-safari", 1), (None, 2)):
            with self.subTest(browser=browser), patch("builtins.print") as output:
                with self.assertRaises(TimeoutError):
                    test_web.run_manual(self.directory, 0, browser, profile_map=True)
                urls = [call.args[0] for call in output.call_args_list if call.args[0].startswith("Open ")]
                self.assertEqual(len(urls), count)
                for url in urls:
                    self.assertTrue(url.endswith("/?report=1&profile=1"))

    def test_map_profile_requires_an_interactive_browser(self):
        result = subprocess.run(
            [sys.executable, "-B", test_web.__file__, str(self.directory), "--profile-map"],
            capture_output=True, text=True, timeout=5,
        )
        self.assertEqual(result.returncode, 2)
        self.assertIn("--profile-map requires --browser or --manual", result.stderr)

    def test_production_loader_must_report_a_known_passing_target(self):
        with patch("builtins.print"):
            for target in ("wasm", "js"):
                test_web.validate("safari", f"passed:{target}\nPassed 13 of 13")
            for invalid in ("failed:js", "passed:unknown", "passed", "failed:wasm"):
                with self.subTest(status=invalid), self.assertRaises(RuntimeError):
                    test_web.validate("firefox", invalid + "\nReport")

    def test_manual_reports_missing_target(self):
        with patch("builtins.print"), self.assertRaisesRegex(TimeoutError, "wasm"):
            test_web.run_manual(self.directory, 0)

    def test_invalid_reports_fail_both_modes(self):
        for report in ("passed:js\nwrong target", "failed:wasm\nFAIL", "passed:wasm\n "):
            with self.subTest(report=report), patch("builtins.print"), self.assertRaises(RuntimeError):
                test_web.validate("wasm", report)

    def test_automatic_runner_requires_a_local_report(self):
        def fake_chrome(executable, origin, ready, timeout):
            self.assertEqual(executable, "fake-chrome")
            report = "passed:wasm\nPassed 1 of 1"
            status, _ = self.request(origin, "/__results", report, sender="https://other.invalid")
            self.assertEqual(status, 403)
            self.assertFalse(ready.is_set())
            self.assertEqual(self.request(origin, "/__results", report)[0], 204)
            self.assertTrue(ready.wait(timeout))

        with patch.object(test_web, "run_browser", fake_chrome), patch("builtins.print"):
            test_web.run(self.directory, "fake-chrome", "wasm", 2)


if __name__ == "__main__":
    unittest.main()
