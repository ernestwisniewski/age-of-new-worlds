#!/usr/bin/env bash
# Render the current client first. Its recipient projection supplies the camera,
# HUD and visible world used by the pinned client in the second pass.
set -euo pipefail
cd "$(dirname "$0")/../.."
archive="${AONW_REFERENCE_REPO:-../aonw}"
revision=c6473641e57eb4337218234669c361db01c45d6e
output="${AONW_HUD_OUTPUT:-$(mktemp -d "${TMPDIR:-/tmp}/aonw-hud.XXXXXXXX")}"
mkdir -p "$output"
output="$(cd "$output" && pwd -P)"
client="$PWD/clients/aonw_flutter"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/aonw-hud-source.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
git -C "$archive" archive --format=tar "$revision" | tar -xf - -C "$scratch"
# The archived renderer only needs the exported view, never a native session.
mv "$scratch/packages/aonw_rust_client/hook/build.dart" "$scratch/unused_build.dart"
mkdir -p "$scratch/test/support"
cp "$client/test/support/"m2_{board,hud}_fixture.dart "$scratch/test/support/"
cp tool/reference/m2_hud_projection.dart.template "$scratch/test/hud_projection.dart"
cp tool/reference/capture_m2_hud_test.dart.template "$scratch/test/m2_hud_test.dart"

capture() (
  cd "$1"
  local target="$2"
  shift 2
  "${FLUTTER:-flutter}" pub get --enforce-lockfile "$@"
  "${FLUTTER:-flutter}" test --no-pub --reporter expanded \
    --dart-define="AONW_HUD_VIEWPORT=${AONW_HUD_VIEWPORT:-}" \
    --dart-define="AONW_HUD_TURNS=${AONW_HUD_TURNS:-all}" \
    --dart-define="AONW_HUD_MAP=${AONW_HUD_MAP:-}" \
    --dart-define="AONW_HUD_OUTPUT=$output" \
    --dart-define="AONW_HUD_MAPS=$client/assets/maps" "$target"
)
capture "$client" test/reference/m2_hud_capture.dart "$@"
capture "$scratch" test/m2_hud_test.dart "$@"
printf 'HUD pairs and recipient snapshots in %s\n' "$output"
