"""Exercise deployment safeguards without Docker, SSH or production credentials."""

import io
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

if __package__:
    from . import build_web, deploy_remote, deploy_server
else:
    import build_web
    import deploy_remote
    import deploy_server


class DeployTest(unittest.TestCase):
    def setUp(self):
        work = TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(self.root)
        for override in (
            patch.object(deploy_server, "ROOT", self.root),
            patch.object(deploy_remote, "ROOT", self.root),
            patch.dict(os.environ, clear=True, PROFILE="prod", DOMAIN="game.example",
                       WEB_DEPLOY_HOST="vps.example", WEB_DEPLOY_USER="game"),
            patch("sys.stdout", new=io.StringIO()),
        ):
            override.start()
            self.addCleanup(override.stop)

    def test_init_is_private_and_never_resets_credentials(self):
        deploy_server.main("init")
        env = Path(".env")
        self.assertEqual(env.stat().st_mode & 0o777, 0o600)
        before = env.read_bytes()
        values = dict(line.split("=", 1) for line in env.read_text().splitlines())
        self.assertEqual(values["SERVERPOD_DATABASE_PASSWORD"], values["POSTGRES_PASSWORD"])
        self.assertNotEqual(values["SERVERPOD_PASSWORD_redis"], values["POSTGRES_PASSWORD"])
        self.assertEqual(values["SERVERPOD_APPLY_MIGRATIONS"], "false")
        self.assertEqual(values["SERVERPOD_WEB_SERVER_PUBLIC_HOST"], "api.game.example")
        self.assertTrue(Path("build/engine-docs").is_dir())
        with self.assertRaises(FileExistsError):
            deploy_server.main("init")
        self.assertEqual(before, env.read_bytes())

    def test_unsafe_inputs_stop_before_writing(self):
        for key, value in (("DOMAIN", "bad.example\nINJECT=1"), ("PROFILE", "dev")):
            with patch.dict(os.environ, {key: value}), self.assertRaises(ValueError):
                deploy_server.main("init")
        with patch.dict(os.environ, DRY_RUN="1"):
            deploy_server.main("init")
        self.assertFalse(Path(".env").exists())

    def test_preflight_validates_the_resolved_service_settings(self):
        deploy_server.main("init")
        env = dict(line.split("=", 1) for line in Path(".env").read_text().splitlines())
        env.update(SERVERPOD_DATABASE_HOST="postgres", SERVERPOD_DATABASE_PORT="5432",
                   SERVERPOD_DATABASE_NAME="aonw", SERVERPOD_DATABASE_USER="aonw",
                   POSTGRES_DB="aonw", POSTGRES_USER="aonw")
        for prefix in ("SERVERPOD_API_SERVER_PUBLIC_", "SERVERPOD_WEB_SERVER_PUBLIC_"):
            env[prefix + "PORT"] = "443"
            env[prefix + "SCHEME"] = "https"
        services = {name: {"environment": env, "ports": [{"host_ip": "127.0.0.1"}]}
                    for name in ("server", "redis", "postgres", "caddy")}
        config = {"services": services, "name": env["COMPOSE_PROJECT_NAME"]}
        deploy_server.check_config(config, "prod")
        for key, value in (
            ("SERVERPOD_DATABASE_HOST", "old"), ("SERVERPOD_SERVICE_SECRET", "replace-with-secret"),
            ("POSTGRES_PASSWORD", "different"), ("SERVERPOD_APPLY_MIGRATIONS", "true"),
            ("SERVERPOD_WEB_SERVER_PUBLIC_HOST", "localhost"),
        ):
            with patch.dict(env, {key: value}), self.assertRaises(ValueError):
                deploy_server.check_config(config, "prod")
        with self.assertRaises(ValueError):
            deploy_server.check_config(config, "staging")
        services["redis"]["ports"][0]["host_ip"] = "0.0.0.0"
        with self.assertRaises(ValueError):
            deploy_server.check_config(config, "prod")

    @patch.object(deploy_server.subprocess, "run")
    @patch.object(deploy_server, "database_version")
    def test_migrations_require_explicit_opt_in_and_known_schema(self, version, run):
        deploy_server.REGISTRY.parent.mkdir(parents=True)
        deploy_server.REGISTRY.write_text("# registry\n\nfirst\nlatest\n")
        for current, allow in (("legacy", True), ("first", False), (None, False)):
            version.return_value = current
            with self.assertRaises(ValueError):
                deploy_server.migrate([], allow)
        version.return_value = "latest"
        deploy_server.migrate([], True)
        run.assert_not_called()
        version.side_effect = [None, "latest"]
        deploy_server.migrate([], True)
        run.assert_called_once()
        self.assertIn("SERVERPOD_SERVER_ROLE=maintenance", run.call_args.args[0])
        self.assertIn("SERVERPOD_APPLY_MIGRATIONS=true", run.call_args.args[0])
        version.side_effect = ["first", "first"]
        with self.assertRaises(ValueError):
            deploy_server.migrate([], True)

    def test_remote_requires_a_destination_and_rejects_unsafe_paths(self):
        for key, value in (
            ("WEB_DEPLOY_HOST", ""), ("WEB_DEPLOY_HOST", "-oProxyCommand=bad"),
            ("REMOTE_DEPLOY_PATH", "/"), ("REMOTE_DEPLOY_PATH", "/srv/../etc"),
            ("REMOTE_DEPLOY_PATH", "/srv/game;echo"), ("BRANCH", "main && echo"),
            ("PROFILE", "dev"), ("DRY_RUN", "yes"),
        ):
            with patch.dict(os.environ, {key: value}), self.assertRaises(ValueError):
                deploy_remote.commands("server")
        command, = deploy_remote.commands("server")
        self.assertIn("game@vps.example", command)
        self.assertIn("make deploy PROFILE=prod BRANCH=main MIGRATE=0", command[-1])

    def write_web_bundle(self, source):
        source.mkdir(parents=True)
        client = Path(__file__).resolve().parents[1] / "clients/aonw_flutter/web"
        for name in ("index.html", "flutter_bootstrap.js", "aonw_worker.js"):
            (source / name).write_bytes((client / name).read_bytes())
        for name in ("main.dart.js", "main.dart.mjs"):
            (source / name).write_bytes(b"compiled()")
        for name in ("main.dart.wasm", "aonw_engine.wasm"):
            (source / name).write_bytes(b"\0asm\x01\0\0\0wasm")
        for renderer in ("canvaskit", "chromium/canvaskit", "skwasm", "skwasm_heavy"):
            stem = source / "canvaskit" / renderer
            stem.parent.mkdir(parents=True, exist_ok=True)
            stem.with_suffix(".js").write_bytes(b"init()")
            stem.with_suffix(".wasm").write_bytes(b"\0asm\x01\0\0\0wasm")

    def test_incomplete_renderer_keeps_the_previous_build(self):
        client = Path(__file__).resolve().parents[1] / "clients/aonw_flutter"
        previous = self.root / "build/web"
        self.write_web_bundle(previous)
        marker = previous / "index.html"
        marker.write_bytes(b"previous build")

        def incomplete_build(command, **kwargs):
            stage = Path(next(arg.split("=", 1)[1] for arg in command if arg.startswith("--output=")))
            self.write_web_bundle(stage)
            (stage / "canvaskit/canvaskit.wasm").unlink()

        with patch.object(build_web, "ROOT", self.root), \
                patch.object(build_web.subprocess, "run", incomplete_build), \
                self.assertRaisesRegex(ValueError, "canvaskit/canvaskit.wasm"):
            build_web.build(client, previous / "aonw_engine.wasm", "flutter", False)
        self.assertEqual(marker.read_bytes(), b"previous build")

    def test_web_preflight_rejects_a_linked_renderer_directory(self):
        source = self.root / "build/web"
        self.write_web_bundle(source)
        target = self.root / "external"
        (source / "canvaskit").rename(target)
        (source / "canvaskit").symlink_to(target, target_is_directory=True)
        with self.assertRaisesRegex(ValueError, "regular file"):
            deploy_remote.commands("web")

    def test_web_preflight_requires_a_complete_bundle_before_upload(self):
        source = Path("build/web")
        self.write_web_bundle(source)
        _, command = deploy_remote.commands("web")
        self.assertTrue(command[-1].endswith("/build/demo/"))
        for path in [p for p in source.rglob("*") if p.is_file()]:
            with self.subTest(name=path.relative_to(source)):
                original = path.read_bytes()
                path.unlink()
                with self.assertRaisesRegex(ValueError, "Missing or empty file"):
                    deploy_remote.commands("web")
                path.write_bytes(original)
        (source / "aonw_engine.wasm").write_bytes(b"<html>not a module</html>")
        with self.assertRaisesRegex(ValueError, "aonw_engine.wasm"):
            deploy_remote.commands("web")

    def test_upload_checks_both_builds_and_preserves_old_assets(self):
        for name in ("homepage", "engine-docs"):
            source, _, _, required = deploy_remote.SITES[name]
            for file in required:
                path = Path(source) / file
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(b"artifact")
            if name == "homepage":
                with self.assertRaises(ValueError):
                    deploy_remote.commands("sites")
        _, homepage, _, docs = deploy_remote.commands("sites")
        for command in (homepage, docs):
            self.assertIn("--backup", command)
            self.assertNotIn("--delete", command)
            self.assertIn("--exclude=/download", command)
            self.assertIn("--exclude=.*", command)
            self.assertTrue(any("build/site-backups/" in arg for arg in command))
        self.assertTrue(docs[-1].endswith("/build/engine-docs/"))
        with self.assertRaises(ValueError):
            deploy_remote.commands("web")
        with self.assertRaises(ValueError):
            deploy_remote.commands("downloads")


if __name__ == "__main__":
    unittest.main()
