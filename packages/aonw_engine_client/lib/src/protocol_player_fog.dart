part of 'protocol_player_view.dart';

final class AonwDiscoveredResource {
  const AonwDiscoveredResource({
    required this.coordinate,
    required this.resource,
  });

  factory AonwDiscoveredResource.fromJson(Object? source) {
    final value = readObject(source, 'discovered resource');
    requireKeys(value, const {'col', 'row', 'resource'}, 'discovered resource');
    return AonwDiscoveredResource(
      coordinate: AonwCoordinate(
        col: readUnsigned(value['col'], 'resource column'),
        row: readUnsigned(value['row'], 'resource row'),
      ),
      resource: AonwMapResource.fromJson(value['resource']),
    );
  }

  final AonwCoordinate coordinate;
  final AonwMapResource resource;
}

final class AonwPlayerFogView {
  const AonwPlayerFogView({
    required this.enabled,
    required this.discoveredHexes,
    required this.visibleHexes,
    this.discoveredResources = const [],
  });

  factory AonwPlayerFogView.fromJson(Object? source) {
    final value = readObject(source, 'player fog view');
    final hasResources = value.containsKey('discoveredResources');
    requireKeys(value, {
      'enabled',
      'discoveredHexes',
      'visibleHexes',
      if (hasResources) 'discoveredResources',
    }, 'player fog view');
    return AonwPlayerFogView(
      enabled: readBool(value['enabled'], 'fog enabled state'),
      discoveredHexes: _coordinates(
        value['discoveredHexes'],
        'discovered fog coordinates',
      ),
      visibleHexes: _coordinates(
        value['visibleHexes'],
        'visible fog coordinates',
      ),
      discoveredResources: hasResources
          ? readList(
              value['discoveredResources'],
              'discovered resources',
              (item, _) => AonwDiscoveredResource.fromJson(item),
            )
          : const [],
    );
  }

  final bool enabled;
  final List<AonwCoordinate> discoveredHexes;
  final List<AonwCoordinate> visibleHexes;
  final List<AonwDiscoveredResource> discoveredResources;
}
