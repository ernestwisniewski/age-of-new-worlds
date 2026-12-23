part of 'combat_preview_modal_test.dart';

final class _ModalFixture {
  _ModalFixture({bool city = false, bool knownHealth = true}) {
    player = testMapScene(
      units: [
        testVisibleUnit(
          hitPoints: knownHealth ? 7 : null,
          maximumHitPoints: knownHealth ? 10 : null,
        ),
        if (!city)
          testVisibleUnit(
            id: 'defender',
            hitPoints: knownHealth ? 2 : null,
            maximumHitPoints: knownHealth ? 4 : null,
            ownerPlayerId: 'enemy',
            coordinate: (col: 1, row: 0),
          ),
      ],
      cities: [
        if (city)
          testCityView(
            id: 'defender-city',
            ownerPlayerId: 'enemy',
            center: (col: 1, row: 0),
            owned: false,
          ),
      ],
    ).player;
    initial = CombatState(
      attackerUnitId: 'preview-commander',
      defenderCoordinate: (col: 1, row: 0),
      correlationId: 1,
      preview: attackTestPreview(
        kind: city ? CombatTargetKindView.city : CombatTargetKindView.unit,
        targetId: city ? 'defender-city' : 'defender',
      ),
    );
    value = ValueNotifier((state: initial, player: player));
    navigation = MapGamepadNavigation(onOwnerChanged: () {}, returnToMap: () {})
      ..setAvailable(true);
  }

  late final PlayerMapView player;
  late final CombatState initial;
  late final ValueNotifier<({CombatState state, PlayerMapView player})> value;
  late final MapGamepadNavigation navigation;
  var confirms = 0;
  var cancels = 0;
  final choices = <CityConquestActionView>[];
  Object scope = Object();

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool enabled = true,
    String? mapHash,
  }) async {
    final map = testMapScene(contentHash: mapHash).map;
    addTearDown(value.dispose);
    addTearDown(navigation.dispose);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        theme: AonwTheme.dark,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: MapGamepadNavigationScope(
              navigation: navigation,
              child: Scaffold(
                body:
                    ValueListenableBuilder<
                      ({CombatState state, PlayerMapView player})
                    >(
                      valueListenable: value,
                      builder: (context, data, _) => CombatPreviewModalHost(
                        key: ValueKey(scope),
                        state: data.state,
                        player: data.player,
                        map: map,
                        enabled: enabled,
                        canCancel: true,
                        onConfirm: () => confirms++,
                        onCancel: () => cancels++,
                        onCityConquestAction: (choice) {
                          choices.add(choice);
                          value.value = (
                            state: data.state.copyWith(
                              cityConquestAction: choice,
                            ),
                            player: data.player,
                          );
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}
