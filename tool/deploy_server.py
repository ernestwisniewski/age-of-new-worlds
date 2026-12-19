#!/usr/bin/env python3
"""Prepare or deploy the self-hosted Compose stack on the VPS."""

import argparse
import json
import os
from pathlib import Path
import re
import secrets
import shlex
import subprocess


ROOT = Path(__file__).resolve().parents[1]
REGISTRY = Path("server/migrations/migration_registry.txt")


def initialize(profile, domain):
    label = r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
    if len(domain) > 246 or not re.fullmatch(rf"{label}(?:\.{label})+", domain):
        raise ValueError("Set DOMAIN to the website hostname, e.g. DOMAIN=aonw.net")
    database_password = secrets.token_hex(32)
    values = {
        "COMPOSE_PROJECT_NAME": f"age-of-new-worlds-{profile}",
        "AONW_SERVER_IMAGE": f"aonw-server:{profile}",
        "SERVERPOD_SERVER_ID": profile,
        "SERVERPOD_APPLY_MIGRATIONS": "false",
        "POSTGRES_PASSWORD": database_password,
        "SERVERPOD_DATABASE_PASSWORD": database_password,
        "SERVERPOD_SERVICE_SECRET": secrets.token_hex(32),
        "SERVERPOD_PASSWORD_redis": secrets.token_hex(32),
        "SERVERPOD_PASSWORD_emailSecretHashPepper": secrets.token_hex(32),
        "SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey": secrets.token_hex(64),
        "SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper": secrets.token_hex(32),
        "AONW_HOMEPAGE_HOST": domain,
        "AONW_ENGINE_DOCS_HOST": f"engine.{domain}",
        "AONW_DEMO_HOST": f"demo.{domain}",
        "AONW_API_HOST": f"api.{domain}",
        "SERVERPOD_API_SERVER_PUBLIC_HOST": f"api.{domain}",
        "SERVERPOD_WEB_SERVER_PUBLIC_HOST": f"api.{domain}",
        "SERVERPOD_PASSWORD_googleDesktopRedirectUri": f"https://api.{domain}/auth/google/callback",
    }
    for site in ("homepage", "engine-docs", "demo"):
        (Path("build") / site).mkdir(parents=True, exist_ok=True)
    # Never overwrite an existing deployment's credentials, even on a retry.
    fd = os.open(".env", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as stream:
        for key, value in values.items():
            print(f"{key}={value}", file=stream)
    print(f"Created .env for {profile} and empty site directories where needed.")


def output(*args):
    return subprocess.check_output(args, text=True).strip()


def check_config(config, profile):
    services = config["services"]
    server = services["server"]["environment"]
    database = services["postgres"]["environment"]
    host = services["caddy"]["environment"]["AONW_API_HOST"]
    if config["name"] != f"age-of-new-worlds-{profile}":
        raise ValueError(f"Expected COMPOSE_PROJECT_NAME=age-of-new-worlds-{profile} in .env")
    if server["SERVERPOD_APPLY_MIGRATIONS"] != "false":
        raise ValueError("Keep SERVERPOD_APPLY_MIGRATIONS=false in .env. Use MIGRATE=1 once.")
    if any(str(value).startswith("replace-with-") for value in server.values()):
        raise ValueError("Replace all example credentials in .env")
    for field in ("NAME", "USER", "PASSWORD"):
        key = "POSTGRES_DB" if field == "NAME" else "POSTGRES_" + field
        if database[key] != server["SERVERPOD_DATABASE_" + field]:
            raise ValueError(f"{key} does not match Serverpod")
    if server["SERVERPOD_DATABASE_HOST"] != "postgres" or server["SERVERPOD_DATABASE_PORT"] != "5432":
        raise ValueError("This deployment manages the bundled PostgreSQL instance only")
    for name in ("server", "postgres", "redis"):
        if any(port.get("host_ip") != "127.0.0.1" for port in services[name]["ports"]):
            raise ValueError(f"{name} must be bound to loopback")
    for kind in ("API", "WEB"):
        prefix = f"SERVERPOD_{kind}_SERVER_PUBLIC_"
        if [server[prefix + key] for key in ("HOST", "PORT", "SCHEME")] != [host, "443", "https"]:
            raise ValueError(f"Configure {prefix}HOST, PORT and SCHEME for https://{host}")


def database_version(compose):
    def sql(query):
        return output(*compose, "exec", "-T", "postgres", "sh", "-ec",
                      'exec psql -XAt -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" '
                      '-d "$POSTGRES_DB" -c "$1"', "psql", query)

    if sql("SELECT to_regclass('public.serverpod_migrations')"):
        version = sql("SELECT version FROM serverpod_migrations WHERE module = 'aonw'")
        if version:
            return version
        raise ValueError("Database has no AoNW migration record")
    if sql("SELECT 1 FROM pg_tables WHERE schemaname = 'public' LIMIT 1"):
        raise ValueError("Unrecognized non-empty database. Refusing to initialize it.")
    return None


def migrate(compose, allow):
    versions = [line.strip() for line in REGISTRY.read_text().splitlines()
                if line.strip() and not line.startswith("#")]
    current = database_version(compose)
    if current == versions[-1]:
        return
    if current and current not in versions:
        raise ValueError("Unknown AoNW schema. Do not mount the legacy database here.")
    if not allow:
        raise ValueError("Schema change required. Back up existing data and rerun with MIGRATE=1.")
    if current:
        subprocess.run([*compose, "stop", "server"], check=True)
    subprocess.run([*compose, "run", "--rm", "--no-deps", "-T",
                    "-e", "SERVERPOD_SERVER_ROLE=maintenance",
                    "-e", "SERVERPOD_APPLY_MIGRATIONS=true", "server"], check=True)
    if database_version(compose) != versions[-1]:
        raise ValueError("Migration failed to reach the expected AoNW schema")


def release(compose, clean, allow_migration):
    def run(*args):
        subprocess.run([*compose, *args], check=True)

    run("run", "--rm", "--no-deps", "-T", "caddy", "caddy", "validate",
        "--config", "/etc/caddy/Caddyfile")
    run("build", *(["--no-cache"] if clean else []), "server")
    run("up", "-d", "--wait", "--wait-timeout", "90", "postgres", "redis")
    migrate(compose, allow_migration)
    run("up", "-d", "--no-build", "--wait", "--wait-timeout", "120", "server")
    # Test the new origin even if public DNS still points to the old machine.
    for service, path in (("API", "/readyz"), ("WEB", "/api/stats")):
        run("exec", "-T", "server", "sh", "-ec",
            'code=$(curl -fsS --retry 10 --retry-delay 2 --retry-all-errors --max-time 5 '
            f'-w "%{{http_code}}" -o /dev/null "http://127.0.0.1:$SERVERPOD_{service}_SERVER_PORT{path}")\n'
            f'test "$code" = 200 || {{ echo "{path} returned HTTP $code"; exit 1; }}')
    # admin is off and the Caddyfile is bind mounted. Reopen it after a Git update.
    run("up", "-d", "--wait", "--wait-timeout", "30", "--no-deps", "--force-recreate", "caddy")
    print("Server ready. Check the public URLs separately after DNS cutover.")


def main(action):
    os.chdir(ROOT)
    profile = os.environ.get("PROFILE", "")
    if profile not in ("prod", "staging"):
        raise ValueError("Specify PROFILE=prod or PROFILE=staging explicitly")
    if os.getenv("DRY_RUN", "0") not in ("0", "1"):
        raise ValueError("DRY_RUN must be 0 or 1")
    dry_run = os.getenv("DRY_RUN") == "1"
    if action == "init":
        if dry_run:
            print("Would create .env and Caddy site directories.")
            return
        initialize(profile, os.environ.get("DOMAIN", ""))
        return
    if not Path(".env").is_file():
        raise ValueError("Missing .env. Run make server-init on a fresh host.")
    if output("git", "status", "--porcelain", "--untracked-files=normal"):
        raise ValueError("Deployment checkout is dirty. Check git status.")
    branch = os.environ.get("BRANCH", "main")
    if output("git", "branch", "--show-current") != branch or not branch:
        raise ValueError("Check out the requested branch first (default main)")
    if action == "pull":
        if not dry_run:
            subprocess.run(["git", "pull", "--ff-only", "origin", branch], check=True)
        return
    compose = shlex.split(os.environ.get("COMPOSE", "docker compose")) + [
        "--env-file", ".env", "-f", "compose.yml", "-f", f"compose.{profile}.yml",
        "--profile", profile,
    ]
    version = next(line.split()[1] for line in Path("clients/aonw_flutter/pubspec.yaml")
                   .read_text().splitlines() if line.startswith("version:"))
    os.environ.setdefault("AONW_APP_VERSION", version)
    check_config(json.loads(output(*compose, "config", "--format", "json")), profile)
    print(f"Checked {profile} at {output('git', 'rev-parse', '--short', 'HEAD')}", flush=True)
    if dry_run:
        print("Dry run. Skipping pull, build, migrations and startup.")
    elif action != "check":
        release(compose, action == "clean", os.environ.get("MIGRATE") == "1")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("init", "check", "pull", "release", "clean"))
    try:
        main(parser.parse_args().action)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"{error}\n")
