"""Exercise the browser runner against loopback fixtures, without Chrome."""

from http.client import HTTPConnection
from pathlib import Path
import subprocess
import sys
import tempfile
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

    def request(self, origin, path, body=None, sender=None):
        endpoint = urlsplit(origin)
        self.assertEqual(endpoint.hostname, "127.0.0.1")
        client = HTTPConnection(endpoint.hostname, endpoint.port, timeout=3)
        try:
            client.request("GET" if body is None else "POST", path,
                           body=body, headers={"Origin": sender or origin})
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
