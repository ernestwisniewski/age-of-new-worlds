#!/usr/bin/env python3
"""Use an explicit SSH destination for backend updates and static uploads."""

import argparse
from datetime import datetime, timezone
import os
from pathlib import Path
import re
import shlex
import subprocess

if __package__:
    from .check_sites import WEB_ARTIFACTS, check_web_content
else:
    from check_sites import WEB_ARTIFACTS, check_web_content


ROOT = Path(__file__).resolve().parents[1]
SITES = {
    "homepage": ("build/homepage", "HOMEPAGE_DEPLOY_DEST", "homepage",
                 ("index.html", "privacy-policy", "stats", "architecture", "assets/main_menu/background2.jpg")),
    "engine-docs": ("build/engine-docs", "ENGINE_DOCS_DEPLOY_DEST", "engine-docs",
                    ("index.html", "architecture/index.html", "aonw_engine/index.html",
                     "assets/main_menu/background2.jpg")),
    "web": ("build/web", "WEB_DEPLOY_DEST", "demo", tuple(WEB_ARTIFACTS)),
    "downloads": ("build/downloads", "DOWNLOAD_DEPLOY_DEST", "homepage/download", ()),
}


def remote_path(value):
    if not re.fullmatch(r"/[A-Za-z0-9_./-]+", value) or any(
        part in ("", ".", "..") for part in value.rstrip("/").split("/")[1:]
    ) or not value.strip("/"):
        raise ValueError("Use an absolute, non-root remote path without spaces or '..'")
    return value.rstrip("/")


def connection(backend):
    def setting(key):
        web = os.getenv("WEB_DEPLOY_" + key, "")
        return os.getenv("REMOTE_DEPLOY_" + key, web) if backend else web

    host, user, key = setting("HOST"), setting("USER"), setting("SSH_KEY")
    if not re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]*", host):
        raise ValueError("Set WEB_DEPLOY_HOST to a hostname, IP address or SSH alias")
    if user and not re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]*", user):
        raise ValueError("Invalid SSH user")
    ssh = ["ssh", "-o", "BatchMode=yes", "-o", "StrictHostKeyChecking=yes"]
    if key:
        identity = Path(key).expanduser()
        if not identity.is_file():
            raise ValueError("SSH key not found")
        ssh.extend(["-i", str(identity.resolve())])
    return ssh, f"{user}@{host}" if user else host


def upload(name, repo, ssh, host, stamp):
    source, override, directory, required = SITES[name]
    source = ROOT / source
    if source.is_symlink() or source.parent.is_symlink():
        raise ValueError("Stage uploads inside build/ without directory symlinks")
    for path in required:
        if not (source / path).is_file() or not (source / path).stat().st_size:
            raise ValueError(f"Missing or empty file: {source / path}")
        if name == "web":
            if (source / path).is_symlink():
                raise ValueError(f"Web artifact must be a regular file: {path}")
            with (source / path).open("rb") as stream:
                check_web_content(path, stream)
    if name == "downloads":
        files = list(source.glob("*"))
        if not files or any(f.is_symlink() or not f.is_file() or f.suffix.lower() not in (".apk", ".zip")
                            or not f.stat().st_size for f in files):
            raise ValueError("Stage only non-empty public .zip or .apk files in build/downloads/")
    target = remote_path(os.getenv(override, f"{repo}/build/{directory}"))
    backup = f"{repo}/build/site-backups/{stamp}/{name}"
    if backup.startswith(target + "/"):
        raise ValueError("Backups must be outside the public directory")
    # Never mirror deletions. Older Rustdoc pages still refer to hashed assets.
    return [
        [*ssh, host, f"mkdir -p {target} {backup}"],
        ["rsync", "-rtc", "--chmod=Du=rwx,Dgo=rx,Fu=rw,Fgo=r", "--delay-updates",
         "--backup", f"--backup-dir={backup}", "--exclude=.*", "--exclude=/download",
         "--exclude=Dockerfile*", "-e", shlex.join(ssh), f"{source}/", f"{host}:{target}/"],
    ]


def commands(scope):
    if os.getenv("DRY_RUN", "0") not in ("0", "1"):
        raise ValueError("DRY_RUN must be 0 or 1")
    repo = remote_path(os.getenv("REMOTE_DEPLOY_PATH", "/srv/age-of-new-worlds"))
    ssh, host = connection(scope == "server")
    if scope == "server":
        profile = os.getenv("PROFILE")
        if profile not in ("prod", "staging"):
            raise ValueError("Specify PROFILE=prod or PROFILE=staging explicitly")
        branch = os.getenv("BRANCH", "main")
        if not re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_./-]*", branch):
            raise ValueError("Invalid branch")
        migrate = "1" if os.getenv("MIGRATE") == "1" else "0"
        return [[*ssh, host, f"cd {repo} && make deploy PROFILE={profile} BRANCH={branch} MIGRATE={migrate}"]]
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    names = ("homepage", "engine-docs") if scope == "sites" else (scope,)
    return [cmd for name in names for cmd in upload(name, repo, ssh, host, stamp)]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scope", choices=("server", "sites", *SITES))
    args = parser.parse_args()
    try:
        for command in commands(args.scope):
            print(shlex.join(command), flush=True)
            if os.getenv("DRY_RUN") != "1":
                subprocess.run(command, check=True)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"{error}\n")
