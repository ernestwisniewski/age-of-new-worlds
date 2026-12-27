part of 'map_test_fixture.dart';

CityView testCityView({
  String id = 'preview-city',
  String ownerPlayerId = 'preview-player',
  String name = 'Preview City',
  MapHexCoordinate center = const (col: 1, row: 1),
  List<MapHexCoordinate>? visibleControlledHexes,
  int population = 1,
  bool owned = true,
  ({int gold, int supply})? roadConnection,
  CityProductionQueueView? productionQueue,
  CityArchitectureView architecture = CityArchitectureView.growthCivic,
}) => CityView(
  id: id,
  ownerPlayerId: ownerPlayerId,
  name: name,
  center: center,
  visibleControlledHexes: visibleControlledHexes ?? [center],
  hitPoints: 10,
  ownedDetails: owned
      ? OwnedCityDetailsView(
          population: population,
          roadConnection: roadConnection,
          productionQueue: productionQueue,
          architecture: architecture,
          storedFood: 0,
          maxHexes: 4,
          territoryRadius: 2,
          workedHexes: const [],
          preferredExpansionHex: null,
        )
      : null,
);

CityFoundingOptionsView testCityFoundingOptionsView({
  String founderUnitId = 'preview-commander',
  List<MapHexCoordinate> selectedControlledHexes = const [],
  bool canConfirm = false,
}) => CityFoundingOptionsView(
  stamp: testSessionStamp(),
  founderUnitId: founderUnitId,
  center: const (col: 0, row: 0),
  selectedControlledHexes: selectedControlledHexes,
  canConfirm: canConfirm,
  availableControlledHexes: const [(col: 1, row: 0), (col: 0, row: 1)],
  rankedAvailableControlledHexes: const [(col: 0, row: 1), (col: 1, row: 0)],
  requiredControlledHexes: 1,
  maximumRadius: 2,
);

CityInspectionView testCityInspectionView({
  String cityId = 'preview-city',
}) => CityInspectionView(
  economy: testCityEconomyView(cityId: cityId),
  workedHexes: CityWorkedHexOptionsView(
    stamp: testSessionStamp(),
    cityId: cityId,
    center: const (col: 1, row: 1),
    controlledHexes: const [(col: 1, row: 0)],
    availableHexes: const [(col: 1, row: 0)],
    selectedHexes: const [],
    effectiveHexes: const [(col: 1, row: 0)],
    limit: 1,
  ),
  expansion: CityExpansionOptionsView(
    stamp: testSessionStamp(),
    cityId: cityId,
    controlledHexes: const [(col: 1, row: 0)],
    preferredHex: null,
    candidates: const [
      CityExpansionCandidateView(
        coordinate: (col: 2, row: 1),
        score: 3,
        distance: 1,
        tileYield: YieldValueView(food: 2, production: 1, gold: 0, defense: 0),
      ),
    ],
  ),
  cityYield: CityYieldView(
    stamp: testSessionStamp(),
    cityId: cityId,
    contributions: const [],
    total: const YieldValueView(food: 2, production: 1, gold: 1, defense: 0),
  ),
);

mixin FakeCitySessionFixture implements CitySessionPort {
  CityFoundingOptionsView? get cityFoundingOptionsResult;
  CityInspectionView? get cityInspection;
  CityCommandResultView? get cityResult;
  CitySessionException? get cityFailure;

  var cityFoundingOptionCalls = 0;
  var cityInspectionCalls = 0;
  Future<void>? cityInspectionWait;
  var cityCommandCalls = 0;
  CityActionView? lastCityAction;

  @override
  Future<CityFoundingOptionsView> cityFoundingOptions({
    required int expectedRevision,
    required String founderUnitId,
    List<MapHexCoordinate>? selectedControlledHexes,
    MapHexCoordinate? toggle,
  }) async {
    cityFoundingOptionCalls += 1;
    final error = cityFailure;
    if (error != null) throw error;
    if (toggle != null && selectedControlledHexes != null) {
      final removing = selectedControlledHexes.contains(toggle);
      return testCityFoundingOptionsView(
        founderUnitId: founderUnitId,
        selectedControlledHexes: removing ? const [] : [toggle],
        canConfirm: !removing,
      );
    }
    return cityFoundingOptionsResult ??
        (throw StateError('No city founding fixture.'));
  }

  @override
  Future<CityInspectionView> inspectCity({
    required int expectedRevision,
    required String cityId,
  }) async {
    cityInspectionCalls += 1;
    if (cityInspectionWait case final wait?) await wait;
    final error = cityFailure;
    if (error != null) throw error;
    return cityInspection ?? (throw StateError('No city inspection fixture.'));
  }

  @override
  Future<CityCommandResultView> executeCityAction({
    required int expectedRevision,
    required CityActionView action,
  }) async {
    cityCommandCalls += 1;
    lastCityAction = action;
    final error = cityFailure;
    if (error != null) throw error;
    return cityResult ?? (throw StateError('No city command fixture.'));
  }
}
