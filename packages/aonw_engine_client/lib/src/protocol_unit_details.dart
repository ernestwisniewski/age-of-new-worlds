part of 'protocol_player_view.dart';

final class AonwOwnedUnitDetails {
  const AonwOwnedUnitDetails({
    required this.canOfferCityFounding,
    required this.canExcavateArtifact,
    required this.canStoreArtifact,
    required this.army,
    required this.queuedPath,
    required this.merchantTradeRoute,
    required this.workerJob,
    required this.cityFoundingJob,
    required this.workerAssignment,
    required this.excavatingArtifactId,
    required this.workerBuildCharges,
    required this.experiencePoints,
    this.hasArmySupply = false,
  });

  factory AonwOwnedUnitDetails.fromJson(Object? source) {
    final value = readObject(source, 'owned unit details');
    final hasSupply = value.containsKey('hasArmySupply');
    requireKeys(value, {
      ..._ownedUnitDetailFields,
      if (hasSupply) 'hasArmySupply',
    }, 'owned unit details');
    if (hasSupply && value['hasArmySupply'] != true) {
      throw const FormatException('Invalid AoNW army supply flag.');
    }
    return AonwOwnedUnitDetails(
      hasArmySupply: hasSupply,
      canOfferCityFounding: readBool(
        value['canOfferCityFounding'],
        'canOfferCityFounding',
      ),
      canExcavateArtifact: readBool(
        value['canExcavateArtifact'],
        'canExcavateArtifact',
      ),
      canStoreArtifact: readBool(value['canStoreArtifact'], 'canStoreArtifact'),

      army: readList(
        value['army'],
        'unit army',
        (item, _) => AonwArmyTroop.fromJson(item),
      ),
      queuedPath: value['queuedPath'] == null
          ? null
          : AonwQueuedMovePath.fromJson(value['queuedPath']),
      merchantTradeRoute: value['merchantTradeRoute'] == null
          ? null
          : AonwMerchantTradeRoute.fromJson(value['merchantTradeRoute']),
      workerJob: value['workerJob'] == null
          ? null
          : AonwWorkerJobView.fromJson(value['workerJob']),
      cityFoundingJob: value['cityFoundingJob'] == null
          ? null
          : AonwCityFoundingJobView.fromJson(value['cityFoundingJob']),
      workerAssignment: value['workerAssignment'] == null
          ? null
          : AonwCoordinate.fromJson(value['workerAssignment']),
      excavatingArtifactId: readNullableString(
        value['excavatingArtifactId'],
        'excavating artifact id',
      ),
      workerBuildCharges: readUnsigned(
        value['workerBuildCharges'],
        'worker build charges',
      ),
      experiencePoints: readUnsigned(
        value['experiencePoints'],
        'unit experience points',
      ),
    );
  }

  final bool hasArmySupply;
  final bool canOfferCityFounding;
  final bool canExcavateArtifact;
  final bool canStoreArtifact;
  final List<AonwArmyTroop> army;
  final AonwQueuedMovePath? queuedPath;
  final AonwMerchantTradeRoute? merchantTradeRoute;
  final AonwWorkerJobView? workerJob;
  final AonwCityFoundingJobView? cityFoundingJob;
  final AonwCoordinate? workerAssignment;
  final String? excavatingArtifactId;
  final int workerBuildCharges;
  final int experiencePoints;
}

const _ownedUnitDetailFields = {
  'canOfferCityFounding',
  'canExcavateArtifact',
  'canStoreArtifact',
  'army',
  'queuedPath',
  'merchantTradeRoute',
  'workerJob',
  'cityFoundingJob',
  'workerAssignment',
  'excavatingArtifactId',
  'workerBuildCharges',
  'experiencePoints',
};
