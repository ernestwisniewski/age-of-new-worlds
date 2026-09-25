"""Run generated SDK and Flutter journeys against an isolated loopback host.

Invoked by run_server_integration.sh public-client, which owns PostgreSQL.
Only the child server is terminated; existing development services are untouched.
"""

import argparse
import os
from pathlib import Path
import secrets
import signal
import socket
import subprocess
import tempfile
import time


ROOT = Path(__file__).resolve().parent.parent


def free_server_ports():
    for _ in range(100):
        base = 20000 + secrets.randbelow(40000)
        sockets = []
        try:
            for port in range(base, base + 3):
                candidate = socket.socket()
                sockets.append(candidate)
                candidate.bind(("127.0.0.1", port))
            return base
        except OSError:
            continue
        finally:
            for candidate in sockets:
                candidate.close()
    raise RuntimeError("Could not reserve three loopback server ports")


def server_environment(base, nonce):
    environment = dict(os.environ)
    environment.update({
        "SERVERPOD_RUN_MODE": "test",
        "SERVERPOD_SERVER_ID": "critical-e2e",
        "SERVERPOD_SERVER_ROLE": "monolith",
        "SERVERPOD_LOGGING_MODE": "normal",
        "SERVERPOD_APPLY_MIGRATIONS": "true",
        "SERVERPOD_APPLY_REPAIR_MIGRATION": "false",
        "SERVERPOD_DATABASE_HOST": "localhost",
        "SERVERPOD_DATABASE_NAME": "aonw_test",
        "SERVERPOD_DATABASE_USER": "aonw",
        "SERVERPOD_DATABASE_DIALECT": "postgres",
        "SERVERPOD_DATABASE_REQUIRE_SSL": "false",
        "SERVERPOD_DATABASE_IS_UNIX_SOCKET": "false",
        "SERVERPOD_REDIS_ENABLED": "false",
        "SERVERPOD_FUTURE_CALL_EXECUTION_ENABLED": "false",
        "SERVERPOD_SESSION_PERSISTENT_LOG_ENABLED": "false",
        "SERVERPOD_SESSION_CONSOLE_LOG_ENABLED": "false",
        "SERVERPOD_SERVICE_SECRET": "isolated-service-secret",
        "SERVERPOD_PASSWORD_emailSecretHashPepper": "isolated-email-secret",
        "SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey": "isolated-jwt-key",
        "SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper": "isolated-refresh-pepper",
        "AONW_SERVERPOD_CRITICAL_E2E_PORT": str(base),
        "AONW_TEST_DATABASE_PORT": os.environ["SERVERPOD_DATABASE_PORT"],
        "AONW_SERVERPOD_CRITICAL_E2E_READY_NONCE": nonce,
    })
    for kind, port in zip(("API", "INSIGHTS", "WEB"), range(base, base + 3)):
        prefix = f"SERVERPOD_{kind}_SERVER_"
        environment.update({
            prefix + "PORT": str(port),
            prefix + "PUBLIC_PORT": str(port),
            prefix + "PUBLIC_HOST": "127.0.0.1",
            prefix + "PUBLIC_SCHEME": "http",
        })
    return environment


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dart", required=True)
    parser.add_argument("--flutter", required=True)
    args = parser.parse_args()
    signal.signal(signal.SIGTERM, _interrupt)
    base, nonce = free_server_ports(), secrets.token_hex(32)
    host = f"http://127.0.0.1:{base}/"
    with tempfile.TemporaryDirectory(prefix="aonw-public-journey-") as temp:
        log_path = Path(temp) / "server.log"
        with log_path.open("w") as log:
            server = subprocess.Popen(
                [args.dart, "run", "test/support/critical_e2e_server.dart"],
                cwd=ROOT / "server", env=server_environment(base, nonce),
                stdout=log, stderr=subprocess.STDOUT,
            )
            try:
                deadline = time.monotonic() + 180
                marker = f"AONW_CRITICAL_E2E_READY {nonce}"
                while marker not in log_path.read_text():
                    if server.poll() is not None or time.monotonic() >= deadline:
                        raise RuntimeError("Isolated server failed to become ready")
                    time.sleep(0.2)
                subprocess.run(
                    [args.dart, "run", "tool/critical_e2e.dart", "--host", host],
                    cwd=ROOT / "packages/aonw_server_client", check=True,
                    timeout=240,
                )
                subprocess.run(
                    [args.flutter, "test", "--no-pub", "--timeout", "5m",
                     f"--dart-define=AONW_MULTIPLAYER_TEST_HOST={host}",
                     "test_live/multiplayer_server_test.dart"],
                    cwd=ROOT / "clients/aonw_flutter", check=True, timeout=600,
                )
            except BaseException:
                print(log_path.read_text()[-16000:], flush=True)
                raise
            finally:
                server.terminate()
                try:
                    server.wait(timeout=15)
                except subprocess.TimeoutExpired:
                    server.kill()
                    server.wait(timeout=15)


def _interrupt(_signal, _frame):
    raise KeyboardInterrupt("Public journey interrupted")


if __name__ == "__main__":
    main()
