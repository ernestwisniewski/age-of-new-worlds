#!/bin/bash
# Test a clean copy of the archived game, including its locked dependencies.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
archive="${AONW_REFERENCE_REPO:-../aonw}"
revision=c6473641e57eb4337218234669c361db01c45d6e
git -C "$archive" cat-file -e "$revision^{commit}"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/aonw-reference.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
git -C "$archive" archive --format=tar "$revision" | tar -xf - -C "$scratch"
cd "$scratch"
if [[ "${1:-}" == --full-matches ]]; then
  shift
  flutter pub get --enforce-lockfile >&2
  dart --packages=.dart_tool/package_config.json \
    "$root/tool/fixtures/archived_matches.dart" "$scratch" "$@"
  exit 0
fi
(
  cd packages/aonw_core
  dart pub get --enforce-lockfile
  dart test --reporter expanded \
    test/game/initial_resource_distribution_test.dart \
    test/game/domain/artifact/world_artifact_generator_test.dart \
    test/game/match_rules_test.dart \
    test/game/domain/state/canonical_game_snapshot_codec_test.dart
)
flutter pub get --enforce-lockfile
flutter test --no-pub --reporter expanded \
  test/game/infrastructure/persistence/initial_game_snapshot_factory_test.dart \
  test/game/local_game_persistence_flow_test.dart \
  test/game/application/services/replay_service_test.dart \
  test/game/application/services/event_log_replay_service_test.dart
