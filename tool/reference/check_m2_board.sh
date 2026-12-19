#!/usr/bin/env bash
# Capture both complete Flame viewports and print pixel differences. The pair
# records known rendering differences. It is not a claim of pixel equality.
# AONW_BOARD_OUTPUT overrides the destination for reviewing or refreshing PNGs.
set -euo pipefail
cd "$(dirname "$0")/../.."
archive="${AONW_REFERENCE_REPO:-../aonw}"
revision=c6473641e57eb4337218234669c361db01c45d6e
output="${AONW_BOARD_OUTPUT:-$(mktemp -d "${TMPDIR:-/tmp}/aonw-board.XXXXXXXX")}"
ratio="${AONW_BOARD_DPR:-1}"
case "$ratio" in
  1|2|3) ;;
  *) echo 'AONW_BOARD_DPR must be 1, 2 or 3' >&2; exit 2 ;;
esac
mkdir -p "$output"
output="$(cd "$output" && pwd -P)"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/aonw-board-source.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
git -C "$archive" archive --format=tar "$revision" | tar -xf - -C "$scratch"

# The old renderer can consume a read-only projection without the old engine.
mv "$scratch/packages/aonw_rust_client/hook/build.dart" "$scratch/unused_build.dart"
# Expose the private discovery widget only in the disposable archive.
cat >> "$scratch/lib/game/presentation/widgets/technology/technology_discovery_popup_overlay.dart" <<'DART'

Future<void> showBoardDiscovery(BuildContext context, String player) async {
  await showGameModal<_TechnologyDiscoveryDialogResult>(
    context: context,
    builder: (_) => _TechnologyDiscoveryDialog(
      technologyId: TechnologyId.mining,
      playerName: player,
      gamepadRouter: null,
    ),
  );
}
DART
client=clients/aonw_flutter
mkdir -p "$scratch/test/support"
cp "$client/test/support/m2_board_fixture.dart" "$scratch/test/support/"
cp "$client/assets/maps/aonw2_starter/map.json" "$scratch/starter.json"
cp tool/reference/capture_m2_board_test.dart.template "$scratch/test/m2_board_test.dart"
capture() {
  "${FLUTTER:-flutter}" test --no-pub --reporter expanded \
    --dart-define="AONW_BOARD_DPR=$ratio" \
    --dart-define="AONW_BOARD_OUTPUT=$output" "$1"
}
(
  cd "$scratch"
  "${FLUTTER:-flutter}" pub get --enforce-lockfile "$@"
  capture test/m2_board_test.dart
)
(
  cd "$client"
  "${FLUTTER:-flutter}" pub get --enforce-lockfile "$@"
  capture test/game/m2_board_test.dart
)
printf 'Full board pairs in %s\n' "$output"
