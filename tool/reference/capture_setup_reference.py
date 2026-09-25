"""Capture source setup and lobby layouts without network or saved-game access."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import uuid


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--flutter", default="flutter")
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    suffix = "aonw_setup_capture_" + uuid.uuid4().hex
    original = source / "test/game/lobby_screen_test.dart"
    fixture = original.read_text()
    parts = re.findall(r"^part '([^']+)';$", fixture, flags=re.MULTILINE)
    fixture = re.sub(r"^part '[^']+';\n", "", fixture, flags=re.MULTILINE)
    for part in parts:
        contents = (original.parent / part).read_text()
        fixture += re.sub(r"^part of '[^']+';\n", "", contents)
    fixture = fixture.replace("void main() {", "void registerSourceTests() {")
    fixture = fixture.replace(
        "import 'package:flutter/material.dart';",
        "import 'package:flutter/material.dart';\nimport 'package:aonw/shared/theme/game_ui_theme.dart';",
    )
    fixture = fixture.replace(
        "final providerOverrides = [", "addTearDown(router.dispose);\n  final providerOverrides = [",
    ).replace(
        "child: MaterialApp.router(",
        "child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: ThemeData("
        "brightness: Brightness.dark, fontFamily: GameUiTheme.bodyFont, "
        "scaffoldBackgroundColor: GameUiTheme.bg, colorScheme: ColorScheme.fromSeed("
        "seedColor: GameUiTheme.gold, brightness: Brightness.dark, surface: GameUiTheme.surface)),",
    )
    fixture += """
GameRepository captureRepository() => _FakeGameRepository();
WorldMap captureMap() => _map(cols: 20, rows: 20);
Future<void> pumpLobbyCapture(WidgetTester tester, {required bool queue}) async {
  await _pumpMultiplayerLobby(tester, _FakeGameRepository(),
    _FakeNetworkSessionClient(), _multiplayerSessionStore(),
    liveEvents: _NoopLiveEvents());
  if (queue) await _enterQuickplay(tester);
}
"""
    template = Path(__file__).with_name("capture_setup_test.dart.template").read_text()
    files = {
        source / f"test/game/{suffix}.dart": fixture,
        source / f"test/{suffix}_test.dart": template.replace("CAPTURE_FIXTURE", suffix),
    }
    created = []
    try:
        for path, contents in files.items():
            with path.open("x") as destination:
                destination.write(contents)
            created.append(path)
        subprocess.run([
            args.flutter, "test", "--no-pub", "--timeout", "5m",
            f"--dart-define=AONW_REFERENCE_OUTPUT={output}", str(created[-1]),
        ], cwd=source, check=True)
        manifest = {
            "sourceRevision": subprocess.check_output(
                ["git", "rev-parse", "HEAD"], cwd=source, text=True).strip(),
            "kind": "source setup and lobby widget capture",
            "fixture": "Single setup/review with authored Verdantia; source fake network session, match client and no-op live events for lobby/quickplay",
            "limitations": "Viewport classes, not native devices. In-memory fixtures only; no account or network service. Current target setup content follows .codex/ui-screens.",
            "images": {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                       for p in sorted(output.glob("*.png"))},
        }
        (output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    finally:
        for path in created:
            if path.exists() and path.read_text() == files[path]:
                path.unlink()


if __name__ == "__main__":
    main()
