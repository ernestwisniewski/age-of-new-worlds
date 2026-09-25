"""Capture the source renderer and populated HUD in three viewport classes."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import uuid


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--flutter", default="flutter")
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    suffix = "aonw_capture_" + uuid.uuid4().hex
    helper = source / f"test/game/support/{suffix}.dart"
    test = source / f"test/{suffix}_test.dart"
    states = source / f"test/{suffix}_states.dart"
    original = source / "test/game/support/game_hud_external_fixtures.dart"
    fixture = original.read_text().replace(
        "import 'package:flutter/material.dart';",
        "import 'package:flutter/material.dart';\nimport 'package:flame/game.dart';",
    ).replace(
        "await tester.pumpWidget(\n      ProviderScope(",
        "await tester.pumpWidget(\n      RepaintBoundary(key: const Key('reference.capture'), child: ProviderScope(",
    ).replace(
        "\n      ),\n    );",
        "\n      )),\n    );",
    ).replace(
        "child: MaterialApp(",
        "child: MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(fontFamily: 'Lato'),",
    ).replace(
        "body: GameHud(",
        "body: Stack(fit: StackFit.expand, children: ["
        "GameWidget(game: activeRenderer), GameHud(",
    ).replace(
        "aiAutopilotEnabled: aiAutopilotEnabled,\n            ),",
        "aiAutopilotEnabled: aiAutopilotEnabled,\n            ),]),",
    )
    template = Path(__file__).with_name("capture_map_test.dart.template").read_text()
    state_template = Path(__file__).with_name("capture_map_states.dart.template").read_text()
    files = {
        helper: fixture,
        test: template.replace("CAPTURE_FIXTURE", suffix),
        states: state_template.replace("CAPTURE_FIXTURE", suffix),
    }
    created = []
    try:
        for path, contents in files.items():
            with path.open("x") as destination:
                destination.write(contents)
            created.append(path)
        subprocess.run([
            args.flutter, "test", "--no-pub", "--timeout", "5m",
            f"--dart-define=AONW_REFERENCE_OUTPUT={output}", str(test),
        ], cwd=source, check=True)
        revision = subprocess.check_output(
            ["git", "rev-parse", "HEAD"], cwd=source, text=True).strip()
        manifest = {
            "sourceRevision": revision,
            "kind": "source GameRenderer and GameHud widget capture",
            "fixture": "10x8 authored map and Warsaw; additional worker, opposing warrior, diplomacy history and activity events in named scenarios; handoff adds a second participant's settler; outcome uses terminal metadata",
            "limitations": "Viewport classes, not native devices or production saves. Source interaction intents open worker/combat panels without resolving gameplay. Fog and camera snapshots use explicit fixture changes. Reduced motion.",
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
