#!/usr/bin/env bash
# Compare archived Flutter widgets and labels in a disposable checkout.
set -euo pipefail
cd "$(dirname "$0")/../.."
archive="${AONW_REFERENCE_REPO:-../aonw}"
revision=c6473641e57eb4337218234669c361db01c45d6e
scratch="$(mktemp -d "${TMPDIR:-/tmp}/aonw-m2.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
git -C "$archive" archive --format=tar "$revision" | tar -xf - -C "$scratch"

# The reference widgets never open a game session. Omit the archived FFI
# build hook in this temporary tree so the comparison needs no C toolchain.
mv "$scratch/packages/aonw_rust_client/hook/build.dart" "$scratch/unused_build.dart"
overlay=lib/game/presentation/widgets/technology/technology_discovery_popup_overlay.dart
cat >> "$scratch/$overlay" <<'DART'

Widget testDiscoveryReference() => const _TechnologyDiscoveryDialog(
  technologyId: TechnologyId.mining,
  playerName: 'player',
  gamepadRouter: null,
);
DART

diplomacy="$scratch/lib/game/presentation/widgets/diplomacy"
cat >> "$diplomacy/civilization_met_popup_overlay.dart" <<'DART'

Widget testContactReference() => Builder(builder: (context) {
  final l10n = AppLocalizations.of(context);
  return _CivilizationMetDialog(
    model: _CivilizationMetPopupModel(
      civilizationName: l10n.countryGermany,
      playerName: 'Aleksandra',
      leaderName: l10n.countryLeaderGermany,
      color: const Color(0xff3366aa),
    ),
    gamepadRouter: null,
  );
});
DART
cat >> "$diplomacy/diplomatic_message_popup_overlay.dart" <<'DART'

Widget testProposalReference() => Builder(
  builder: (context) => _DiplomaticProposalDialog(
    fromPlayerName: 'Aleksandra',
    fromPlayerColor: const Color(0xff3366aa),
    proposalLabel: AppLocalizations.of(context).diplomacyProposalTruce,
    gamepadRouter: null,
  ),
);

Widget testMessageReference() => Builder(
  builder: (context) => _DiplomaticMessageDialog(
    fromPlayerName: 'Aleksandra',
    fromPlayerColor: const Color(0xff3366aa),
    topicLabel: AppLocalizations.of(context).diplomacyMessageAvoidEscalation,
    gamepadRouter: null,
  ),
);
DART

goldens=clients/aonw_flutter/test
cp "$goldens"/game/goldens/archived_{objective_markers,inspection,city_health,city_capitals}.png "$scratch/test/"
cp "$goldens/support/archived_golden.dart" "$scratch/test/"
for dir in goldens goldens/macos_arm64; do
  mkdir -p "$scratch/test/$dir"
  cp "$goldens/game/$dir/archived_fog.png" "$scratch/test/$dir/"
  cp "$goldens/features/research/presentation/$dir"/archived_research_discovery_{pl,de,en}.png "$scratch/test/$dir/"
done
cp "$goldens"/game/goldens/map_{route_turns,stored_route,route_animation}.png "$scratch/test/goldens/"
cp tool/reference/check_m2_routes_test.dart.template "$scratch/test/m2_routes_test.dart"
cp tool/reference/check_m2_visuals_test.dart.template "$scratch/test/m2_visuals_test.dart"
cp tool/reference/capture_m2_outcome_test.dart.template "$scratch/test/m2_outcome_test.dart"
cp "$goldens/features/objectives/presentation/goldens/"outcome_{phone,tablet,desktop}.png "$scratch/test/goldens/"
cp tool/reference/capture_m2_diplomacy_test.dart.template "$scratch/test/m2_diplomacy_test.dart"
cp "$goldens/features/diplomacy/presentation/goldens/"diplomacy_{event_contact,notice_phone,notice_message}.png "$scratch/test/goldens/"
cp tool/reference/capture_m2_technology_test.dart.template "$scratch/test/m2_technology_test.dart"
cp "$goldens/features/research/presentation/goldens/"technology_details_{pl,en}.png "$scratch/test/goldens/"
# Generate the labels from a native session before entering the archive.
(
  cd clients/aonw_flutter
  "${FLUTTER:-flutter}" test --no-pub --reporter expanded \
    --dart-define="AONW_TECHNOLOGY_LABELS=$scratch/test/technology_labels.json" \
    test/reference/m2_technology_capture.dart
)

# Resolve export paths before entering the disposable checkout.
for output in AONW_DIPLOMACY_OUTPUT AONW_TECHNOLOGY_OUTPUT; do
  if [[ -n "${!output:-}" ]]; then
    mkdir -p "${!output}"
    export "$output=$(cd "${!output}" && pwd -P)"
  fi
done
cd "$scratch"
"${FLUTTER:-flutter}" pub get --enforce-lockfile "$@"
"${FLUTTER:-flutter}" test --no-pub --reporter expanded \
  test/m2_visuals_test.dart test/m2_routes_test.dart test/m2_outcome_test.dart \
  test/m2_diplomacy_test.dart test/m2_technology_test.dart
