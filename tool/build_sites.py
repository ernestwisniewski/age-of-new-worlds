#!/usr/bin/env python3
"""Stage static sites locally. Do not run against live Caddy bind mounts."""

import argparse
from contextlib import ExitStack
import filecmp
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
SITES = ("homepage", "engine-docs")
MARKER = ".aonw-site"


def stage(name, output):
    source = ROOT / "deploy" / name
    assets = ROOT / "assets"
    output.mkdir()
    if name == "engine-docs":
        engine = ROOT / "engine"
        subprocess.run(
            ["cargo", "doc", "--workspace", "--no-deps", "--locked"],
            cwd=engine, check=True,
        )
        docs = engine / os.environ.get("CARGO_TARGET_DIR", "target") / "doc"
        if not (docs / "aonw_engine/index.html").is_file():
            raise ValueError(f"Missing AoNW engine API documentation in {docs}")
        shutil.copytree(docs, output, dirs_exist_ok=True, ignore=shutil.ignore_patterns(".lock"))

    shutil.copy2(source / "index.html", output)
    for page in source.glob("*/**/index.html"):
        relative = page.relative_to(source)
        # Homepage uses extensionless files, engine uses directory indexes.
        target = output / (relative.parent if name == "homepage" else relative)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(page, target)
    public = output / "assets"
    (public / "main_menu").mkdir(parents=True, exist_ok=True)
    shutil.copy2(assets / "main_menu/background2.jpg", public / "main_menu")
    shutil.copytree(assets / "fonts", public / "fonts")
    shutil.copy2(assets / "homepage/favicon.png", output)
    if name == "homepage":
        shutil.copy2(assets / "homepage/apple-touch-icon.png", output)
        for image in ("logo.png", "aonw-mobile.png"):
            shutil.copy2(assets / image, public)
        shutil.copytree(assets / "homepage/platform-icons", public / "platform-icons")
    (output / MARKER).write_text(name + "\n")


def preserve_previous(output, staged):
    if output.is_symlink() or output.is_mount():
        raise ValueError(f"Refusing to replace linked or mounted site {output}")
    if not output.exists():
        return
    if not output.is_dir():
        raise ValueError(f"Expected a directory at {output}")
    marker = output / MARKER
    owned = (not marker.is_symlink() and marker.is_file()
             and marker.read_text() == output.name + "\n")
    for path in output.rglob("*"):
        if path.is_symlink() or (path.is_dir() and path.is_mount()):
            raise ValueError(f"Refusing to replace linked or mounted content {path}")
        relative = path.relative_to(output)
        if owned or (output.name == "homepage" and relative.parts[0] == "download"):
            continue
        # Adopt pre-marker builds only if every old file is reproduced exactly.
        if (output.name == "engine-docs" and path == output / ".lock"
                and path.is_file() and path.stat().st_size == 0):
            continue  # Older builds copied Rustdoc's empty lock file.
        expected = staged / relative
        if path.is_dir() and expected.is_dir():
            continue
        if not expected.is_file() or not filecmp.cmp(path, expected, shallow=False):
            raise ValueError(f"Unmanaged content in {output}. Move it aside before staging.")
    if output.name == "homepage" and (output / "download").exists():
        # Both trees are on the same filesystem. Avoid copying large releases.
        shutil.copytree(output / "download", staged / "download", copy_function=os.link)


def build(site=None):
    if site is not None and site not in SITES:
        raise ValueError(f"Unknown site {site}")
    names = (site,) if site else SITES
    root = ROOT / "build"
    if root.is_symlink():
        raise ValueError(f"Refusing to stage through symlink {root}")
    root.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=root, prefix=".sites-") as work:
        for name in names:
            staged = Path(work) / name
            stage(name, staged)
            preserve_previous(root / name, staged)

        # Stage every requested site before swapping any existing builds.
        with ExitStack() as rollback:
            for name in names:
                output = root / name
                staged = Path(work) / name
                if output.exists():
                    previous = output.rename(Path(work) / ("old-" + name))
                    rollback.callback(previous.rename, output)
                staged.rename(output)
                rollback.callback(output.rename, staged)
            rollback.pop_all()
    for name in names:
        print(f"Staged {root / name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--site", choices=SITES, help="Stage one site. Defaults to both.")
    try:
        build(parser.parse_args().site)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"{error}\n")
