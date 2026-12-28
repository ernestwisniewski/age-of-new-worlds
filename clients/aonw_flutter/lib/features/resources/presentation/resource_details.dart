import '../../../l10n/l10n.dart';
import '../../cities/read_model/city_view.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/presentation/stability_contributions.dart';
import '../../map/read_model/player_map_view.dart';
import 'resource_strip.dart';
import 'strategic_resource_upkeep.dart';
import 'victory_status_copy.dart';

part 'resource_economy_details.dart';
part 'resource_progress_details.dart';
part 'strategic_resource_summary.dart';

typedef ResourceDetail = ({String label, String value, bool warning});

final class ResourceLine {
  const ResourceLine(this.detail, {this.amount, this.cityId});

  final ResourceDetail detail;
  final int? amount;
  final String? cityId;
}

typedef ResourceSection = ({String title, List<ResourceLine> lines});

List<ResourceSection> resourceSections(
  PlayerMapView player,
  ResourcePopup kind,
  AonwLocalizations l10n,
) => switch (kind) {
  ResourcePopup.science => _scienceSections(player, l10n),
  ResourcePopup.stability => _stabilitySections(player, l10n),
  ResourcePopup.gold => _goldSections(player, l10n),
  ResourcePopup.resources => _strategicSections(player, l10n),
  ResourcePopup.turn => _singleSection(_turnDetails(player, l10n)),
  ResourcePopup.victory => _singleSection(_victoryDetails(player, l10n)),
};

List<ResourceSection> _singleSection(List<ResourceDetail> rows) => [
  (title: '', lines: rows.map(ResourceLine.new).toList()),
];

List<ResourceDetail> resourceDetails(
  PlayerMapView player,
  ResourcePopup kind,
  AonwLocalizations l10n,
) => [
  for (final section in resourceSections(player, kind, l10n))
    for (final line in section.lines) line.detail,
];

ResourceLine _amount(AonwLocalizations l10n, String key, int value) =>
    ResourceLine(
      _detail(l10n, key, signedResourceAmount(value)),
      amount: value,
    );

ResourceDetail _detail(AonwLocalizations l10n, String key, Object value) =>
    (label: l10n.resourceText(key), value: '$value', warning: key == 'warning');

String _cityName(PlayerMapView player, String id, AonwLocalizations l10n) =>
    player.cities.where((city) => city.id == id).firstOrNull?.name ??
    l10n.cityText('title');
