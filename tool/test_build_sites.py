"""Offline tests for local staging. Production bind mounts are never touched."""

import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

if __package__:
    from . import build_sites
else:
    import build_sites


class SiteBuildTest(unittest.TestCase):
    def setUp(self):
        work = TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.home = self.root / "build/homepage"
        self.docs = self.root / "build/engine-docs"
        for path in (
            "deploy/homepage/index.html", "deploy/homepage/architecture/index.html",
            "deploy/engine-docs/index.html", "deploy/engine-docs/architecture/index.html",
            "assets/main_menu/background2.jpg", "assets/fonts/font.ttf",
            "assets/homepage/favicon.png", "assets/homepage/apple-touch-icon.png",
            "assets/homepage/platform-icons/web.svg", "assets/logo.png", "assets/aonw-mobile.png",
            "engine/target/doc/aonw_engine/index.html",
        ):
            file = self.root / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(path)
        for override in (patch.object(build_sites, "ROOT", self.root),
                         patch.dict(os.environ, CARGO_TARGET_DIR="target"),
                         patch("builtins.print")):
            override.start()
            self.addCleanup(override.stop)
        cargo = patch.object(subprocess, "run")
        self.cargo = cargo.start()
        self.addCleanup(cargo.stop)

    def test_homepage_only_preserves_downloads_and_adopts_identical_legacy_files(self):
        download = self.home / "download/game.zip"
        download.parent.mkdir(parents=True)
        download.write_text("archive")
        build_sites.build("homepage")
        (self.home / build_sites.MARKER).unlink()
        build_sites.build("homepage")
        self.cargo.assert_not_called()
        self.assertFalse(self.docs.exists())
        self.assertEqual(download.read_text(), "archive")
        self.assertEqual((self.home / "architecture").read_text(),
                         "deploy/homepage/architecture/index.html")
        self.assertTrue((self.home / "assets/platform-icons/web.svg").is_file())

    def test_engine_only_respects_custom_target_directory(self):
        custom = self.root / "custom-target"
        (self.root / "engine/target").rename(custom)
        for target in ("../custom-target", str(custom)):
            with self.subTest(target=target), patch.dict(os.environ, CARGO_TARGET_DIR=target):
                build_sites.build("engine-docs")
                self.assertTrue((self.docs / "aonw_engine/index.html").is_file())
                self.assertTrue((self.docs / "architecture/index.html").is_file())
                self.assertFalse(self.home.exists())

    def test_failure_on_second_site_keeps_both_old_builds(self):
        build_sites.build()
        self.cargo.assert_called_once_with(
            ["cargo", "doc", "--workspace", "--no-deps", "--locked"],
            cwd=self.root / "engine", check=True,
        )
        (self.root / "deploy/homepage/index.html").write_text("new homepage")
        self.cargo.side_effect = subprocess.CalledProcessError(1, ["cargo"])
        with self.assertRaises(subprocess.CalledProcessError):
            build_sites.build()
        self.assertEqual((self.home / "index.html").read_text(), "deploy/homepage/index.html")
        self.assertTrue((self.docs / "aonw_engine/index.html").is_file())
        self.assertEqual(set(self.home.parent.iterdir()), {self.home, self.docs})

    def test_failed_swap_restores_both_builds(self):
        build_sites.build()
        (self.root / "deploy/homepage/index.html").write_text("new homepage")
        rename = Path.rename

        def fail_on_second_site(source, dest):
            if source.name == "engine-docs" and dest == self.docs:
                raise OSError("swap failed")
            return rename(source, dest)

        with patch.object(Path, "rename", fail_on_second_site), self.assertRaises(OSError):
            build_sites.build()
        self.assertEqual((self.home / "index.html").read_text(), "deploy/homepage/index.html")
        self.assertTrue((self.docs / "aonw_engine/index.html").is_file())

    def test_refuses_unmanaged_output_and_links(self):
        self.home.mkdir(parents=True)
        note = self.home / "keep.txt"
        note.write_text("private")
        with self.assertRaises(ValueError):
            build_sites.build("homepage")
        self.assertEqual(note.read_text(), "private")
        note.rename(self.root / "keep.txt")
        note.symlink_to(self.root / "keep.txt")
        with self.assertRaises(ValueError):
            build_sites.build("homepage")
        self.assertTrue(note.is_symlink())
        self.docs.symlink_to(self.home)
        with self.assertRaises(ValueError):
            build_sites.build("engine-docs")
        self.assertTrue(self.docs.is_symlink())


if __name__ == "__main__":
    unittest.main()
