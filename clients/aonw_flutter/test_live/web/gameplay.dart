import 'package:aonw_flutter/app/composition/app_composition.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/infrastructure/storage/platform_game_stores_web.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'map_fog.dart';
import 'map_profile.dart';
import 'map_rendering.dart';
import 'storage.dart';

typedef _Move = ({String unitId, MapHexCoordinate target, String digest});

/// Rebuild the app and Rust session between saving and loading. Only the
/// temporary database survives, never a player's local saves or settings.
Future<void> checkWebGameplay(StringBuffer log, {required bool profile}) =>
    withIsolatedStorage((db) async {
      final expected = await _withApp(BrowserSaveStore(db), _playAndSave);
      final reopened = BrowserSaveStore(db);
      final slot = (await reopened.list()).singleWhere(
        (slot) => !slot.automatic,
      );
      void Function()? checkRelease;
      await _withApp(reopened, (controller) async {
        await _tapKey(const ValueKey('load-game'));
        await _tapKey(ValueKey('continue-game-${slot.id}'));
        await _waitForMap();
        final state = controller.state as GameSessionReady;
        final restored = state.recipient;
        if (restored.stamp.stateDigest != expected.digest ||
            restored.controlledUnitById(expected.unitId)?.coordinate !=
                expected.target) {
          throw StateError('Resumed Dravonia diverged from the played turn');
        }
        final element = _find((widget) => widget is FlameMapViewport)!;
        final game = (element.widget as FlameMapViewport).game;
        // The game can finish loading before the last reference image.
        await _until(
          () => game.isLoaded && game.world.referenceLayer.hasDecodedPages,
          'decode the restored map pages',
        );
        log.writeln(
          await checkMapRendering(state.scene.map, game.world.referenceLayer),
        );
        if (profile) {
          await _until(() => !game.mapCamera.hasMotion, 'settle camera');
          checkRelease = await profileMap(game, state.scene.reference, log);
        }
        await checkFogEdges(game, state.scene.map);
      });
      checkRelease?.call();
    });

Future<T> _withApp<T>(
  BrowserSaveStore saves,
  Future<T> Function(MapPresentationController) run,
) async {
  final gateway = EngineGameSessionGateway(assets: rootBundle);
  final app = AppComposition(
    capabilities: gateway.capabilities,
    saveStore: saves,
  ).root;
  final binding = WidgetsBinding.instance;
  final previous = binding.lifecycleState;
  // A background browser tab would suspend automatic unit focus.
  binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  runApp(app);
  try {
    final settings = app.settingsController!;
    await _until(() => settings.isLoaded, 'load settings');
    await settings.update(settings.settings.copyWith(reducedMotion: true));
    return await run(app.mapController);
  } finally {
    runApp(const SizedBox.shrink());
    await binding.endOfFrame;
    await gateway.close();
    if (previous != null) binding.handleAppLifecycleStateChanged(previous);
  }
}

Future<_Move> _playAndSave(MapPresentationController controller) async {
  await _openDravonia();
  final result = await _move(controller);
  await _tapKey(const ValueKey('open-settings'));
  await _until(() => _has('map-options-panel'), 'open quick options');
  await _tapKey(const ValueKey('open-diplomacy'));
  await _until(() => !_has('map-options-panel'), 'leave quick options');
  await _tapKey(const ValueKey('close-diplomacy'));
  await _until(() => !_has('close-diplomacy'), 'return to map');
  await _tapKey(const ValueKey('open-settings'));
  await _tapKey(const ValueKey('map-menu'));
  await _tapKey(const ValueKey('map-save-exit'));
  await _until(() => _has('main-menu-panel'), 'save and exit to menu');
  return result;
}

Future<void> _openDravonia() async {
  await _tapKey(const ValueKey('single-player'));
  await _tapKey(
    const ValueKey(('scenario', LocalGameScenarioView.starterDuel)),
  );
  await _tap(
    (widget) =>
        widget is DropdownMenuItem<LocalGameCatalogEntryView> &&
        widget.value?.id == LocalGameScenarioView.dravonia,
    'choose Dravonia',
  );
  await _until(
    () =>
        _find(
          (widget) =>
              widget.key ==
              const ValueKey(('scenario', LocalGameScenarioView.dravonia)),
        ) !=
        null,
    'selected Dravonia',
  );
  await _tapKey(const ValueKey('continue-to-summary'));
  await _tapKey(const ValueKey('start-game'));
  await _waitForMap();
}

Future<void> _waitForMap() => _until(
  () => _has('map-viewport') && !_has('flame-viewport-loading'),
  'load Dravonia',
);

Future<_Move> _move(MapPresentationController controller) async {
  final element = _find((widget) => widget is FlameMapViewport)!;
  final game = (element.widget as FlameMapViewport).game;
  final box = element.findRenderObject()! as RenderBox;
  GameSessionReady ready() => controller.state as GameSessionReady;
  bool focused() {
    final selection = ready().interaction;
    return selection.moveTargeting &&
        selection.selectedUnitId != null &&
        selection.reachable?.unitId == selection.selectedUnitId &&
        selection.actionDeck?.options != null &&
        game.isLoaded &&
        !game.mapCamera.hasMotion;
  }

  void tapHex(MapHexCoordinate coordinate) {
    final point = game.mapCamera.screenForHex(coordinate)!;
    // Keep the tap on the hex, just below the confirmation button.
    _press(element, box.localToGlobal(Offset(point.x, point.y + 8)));
  }

  await _until(focused, 'initial unit focus');
  final initial = ready();
  if (initial.scene.map.mapId != 'dravonia') throw StateError('Wrong map');
  final revision = initial.recipient.stamp.revision;
  final unit = initial.recipient.units.singleWhere(
    (unit) =>
        unit.ownerPlayerId == initial.recipient.actorPlayerId &&
        unit.id != initial.interaction.selectedUnitId,
  );
  tapHex(unit.coordinate);
  await _until(
    () => focused() && ready().interaction.selectedUnitId == unit.id,
    'switch to ${unit.id}',
  );

  final target = ready().interaction.reachable!.tiles
      .map((tile) => tile.coordinate)
      .firstWhere(
        (hex) =>
            (hex.col - unit.coordinate.col).abs() <= 1 &&
            (hex.row - unit.coordinate.row).abs() <= 1 &&
            initial.recipient.controlledUnitAt(hex) == null,
      );
  tapHex(target);
  await _until(
    () =>
        ready().interaction.route?.target == target &&
        game.world.routeLayer.isVisible,
    'draw route to $target',
  );
  final route = ready().interaction.route!;
  if (route.steps.first.coordinate != unit.coordinate ||
      route.steps.last.coordinate != target ||
      ready().recipient.stamp.revision != revision) {
    throw StateError('Incorrect movement preview');
  }
  tapHex(target);
  await _until(
    () =>
        ready().recipient.stamp.revision > revision &&
        !game.hasActiveUnitEffects &&
        !game.world.routeLayer.isVisible,
    'confirm move and clear route',
  );
  final moved = ready().recipient;
  if (moved.stamp.revision != revision + 1 ||
      moved.controlledUnitById(unit.id)?.coordinate != target) {
    throw StateError('Expected exactly one move to $target');
  }
  return (unitId: unit.id, target: target, digest: moved.stamp.stateDigest);
}

Future<void> _until(bool Function() check, String step) async {
  final timer = Stopwatch()..start();
  do {
    await WidgetsBinding.instance.endOfFrame;
    if (check()) return;
  } while (timer.elapsed < const Duration(seconds: 10));
  throw StateError('Timed out waiting to $step');
}

bool _has(String id) => _find((widget) => widget.key == ValueKey(id)) != null;

Element? _find(bool Function(Widget) match) {
  Element? result;
  void visit(Element element) {
    if (match(element.widget)) {
      final route = ModalRoute.of(element);
      if (route == null || (route.isCurrent && route.animation!.isCompleted)) {
        result = element;
      }
    }
    element.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  return result;
}

Future<void> _tapKey(Key key) => _tap((widget) => widget.key == key, '$key');

Future<void> _tap(bool Function(Widget) match, String step) async {
  await _until(() => _find(match) != null, 'find $step');
  await Scrollable.ensureVisible(_find(match)!, alignment: 0.5);
  await _until(() {
    final element = _find(match);
    if (element == null) return false;
    final box = element.findRenderObject()! as RenderBox;
    final point = box.localToGlobal(box.size.center(Offset.zero));
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      point,
      View.of(element).viewId,
    );
    if (!result.path.any((entry) => entry.target == box)) return false;
    _press(element, point);
    return true;
  }, 'tap $step');
}

var _pointer = 0;

void _press(Element element, Offset position) {
  final viewId = View.of(element).viewId;
  final pointer = ++_pointer;
  WidgetsBinding.instance
    ..handlePointerEvent(
      PointerDownEvent(viewId: viewId, pointer: pointer, position: position),
    )
    ..handlePointerEvent(
      PointerUpEvent(viewId: viewId, pointer: pointer, position: position),
    );
}
