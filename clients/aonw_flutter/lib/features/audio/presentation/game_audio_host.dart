import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../settings/application/client_audio_settings.dart';
import '../../settings/presentation/client_settings_controller.dart';
import '../application/game_audio_port.dart';
import 'game_audio_scope.dart';

final class GameAudioHost extends StatefulWidget {
  const GameAudioHost({
    required this.settings,
    required this.settingsReady,
    required this.child,
    this.audio,
    this.waitForInteraction = kIsWeb,
    super.key,
  });

  final ClientSettingsController settings;
  final Future<void> settingsReady;
  final GameAudioPort? audio;
  final bool waitForInteraction;
  final Widget child;

  @override
  State<GameAudioHost> createState() => _GameAudioHostState();
}

final class _GameAudioHostState extends State<GameAudioHost>
    with WidgetsBindingObserver
    implements GameAudioSession {
  late bool _waitingForInteraction;
  (ClientAudioSettings, bool, bool)? _lastConfiguration;
  var _ready = false;
  var _active = true;
  var _maps = 0;
  var _generation = 0;
  Future<void> _handover = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _waitingForInteraction = widget.waitForInteraction;
    if (_waitingForInteraction) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
      FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    }
    _active =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    widget.settings.addListener(_configure);
    _awaitSettings();
  }

  @override
  void didUpdateWidget(GameAudioHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.waitForInteraction) _stopWaitingForInteraction();
    if (oldWidget.audio != widget.audio) {
      _lastConfiguration = null;
      _handover = Future.wait([_handover, ?oldWidget.audio?.dispose()]);
    }
    if (oldWidget.settings != widget.settings) {
      oldWidget.settings.removeListener(_configure);
      widget.settings.addListener(_configure);
    }
    if (oldWidget.settingsReady != widget.settingsReady ||
        oldWidget.audio != widget.audio) {
      _awaitSettings();
    } else {
      _configure();
    }
  }

  void _awaitSettings() {
    _ready = false;
    final generation = ++_generation;
    unawaited(
      Future.wait([widget.settingsReady, _handover]).then(
        (_) {
          if (!mounted || generation != _generation) return;
          _ready = true;
          _configure();
        },
        onError: (Object error, StackTrace stack) {
          if (!mounted || generation != _generation) return;
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'AoNW audio',
              context: ErrorDescription('while preparing audio settings'),
            ),
          );
        },
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _configure();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) _unlock();
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is KeyDownEvent && !event.synthesized) _unlock();
    return KeyEventResult.ignored;
  }

  void _unlock() {
    _stopWaitingForInteraction();
    _configure();
  }

  void _stopWaitingForInteraction() {
    if (!_waitingForInteraction) return;
    _waitingForInteraction = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
  }

  void _configure() {
    final audio = widget.audio;
    if (!_ready || _waitingForInteraction || !mounted || audio == null) return;
    final settings = widget.settings.settings.audio;
    final mapActive = _maps > 0;
    final configuration = (settings, _active, mapActive);
    if (_lastConfiguration == configuration) return;
    _lastConfiguration = configuration;
    unawaited(audio.configure(settings, active: _active, mapActive: mapActive));
  }

  @override
  void play(GameSoundCue cue) {
    if (_ready && !_waitingForInteraction && _active && mounted) {
      unawaited(widget.audio?.play(cue));
    }
  }

  @override
  VoidCallback acquireMap() {
    _maps++;
    _configure();
    var released = false;
    return () {
      if (released) return;
      released = true;
      _maps--;
      _configure();
    };
  }

  @override
  void dispose() {
    _generation++;
    _stopWaitingForInteraction();
    _ready = false;
    WidgetsBinding.instance.removeObserver(this);
    widget.settings.removeListener(_configure);
    unawaited(widget.audio?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      GameAudioScope(session: this, child: widget.child);
}
