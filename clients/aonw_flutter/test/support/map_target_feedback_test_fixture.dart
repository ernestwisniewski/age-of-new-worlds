import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

PlayerMapView targetFeedbackPlayer(
  PlayerMapView source, {
  MapFogView? fog,
  SessionStampView? stamp,
  String? actorPlayerId,
  List<MatchParticipantView>? participants,
}) => PlayerMapView(
  actorPlayerId: actorPlayerId ?? source.actorPlayerId,
  stamp: stamp ?? source.stamp,
  turnMode: source.turnMode,
  participants: participants ?? source.participants,
  fog: fog ?? source.fog,
  economy: source.economy,
  research: source.research,
  victory: source.victory,
  turnView: source.turnView,
  diplomacy: source.diplomacy,
  units: source.units,
  cities: source.cities,
  artifacts: source.artifacts,
  fieldImprovements: source.fieldImprovements,
  roads: source.roads,
  cityFoundingDraft: source.cityFoundingDraft,
);
