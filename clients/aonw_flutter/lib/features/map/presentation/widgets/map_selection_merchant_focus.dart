part of 'map_selection_overlay.dart';

extension _MapSelectionMerchantFocus on _MapSelectionOverlayState {
  bool get _merchantSelectionOpen =>
      interaction.unitLogistics?.merchantSelection != null;

  ValueChanged<MerchantSelectionMode> get _merchantStartCallback {
    final options = interaction.unitLogistics?.options;
    final intents = {
      for (final mode in MerchantSelectionMode.values)
        mode: options == null
            ? null
            : controller.captureMerchantSelectionStart(
                mode,
                expectedOptions: options,
              ),
    };
    return (mode) {
      final intent = intents[mode];
      if (!mounted || intent == null) return;
      controller.startMerchantSelectionFromIntent(intent: intent);
    };
  }

  VoidCallback get _merchantCancelCallback {
    final intent = interaction.unitLogistics?.merchantSelection;
    return () => controller.cancelMerchantSelection(expectedIntent: intent);
  }

  ValueChanged<String>? get _merchantDestinationCallback {
    final intent = interaction.unitLogistics?.merchantSelection;
    if (intent == null || !controller.canCancelMerchantSelection) return null;
    return (cityId) =>
        controller.selectMerchantDestination(cityId, intent: intent);
  }

  VoidCallback? get _merchantOrderCancelCallback {
    final options = interaction.unitLogistics?.options;
    final unit = _selectedUnit;
    if (options == null || unit == null) return null;
    final mode = unit.merchantRouteDestinationCityId != null
        ? MerchantSelectionMode.tradeRoute
        : MerchantSelectionMode.travelToCity;
    final intent = controller.captureMerchantOrderCancellation(
      mode,
      expectedOptions: options,
    );
    return intent == null
        ? null
        : () => controller.cancelMerchantOrder(intent: intent);
  }

  void _cancelMerchantSelection() {
    if (controller.canCancelMerchantSelection) _merchantCancelCallback();
  }

  KeyEventResult _onSelectionKeyEvent(FocusNode node, KeyEvent event) {
    if (_merchantSelectionOpen &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _cancelMerchantSelection();
      return KeyEventResult.handled;
    }
    return _onArmyKeyEvent(node, event);
  }

  void _updateMerchantFocusRestoration(MapSelectionOverlay oldWidget) {
    _cancelMerchantFocus();
    final previous = oldWidget.interaction.unitLogistics?.merchantSelection;
    if (previous == null ||
        _merchantSelectionOpen ||
        _focusSelectionScope(oldWidget) != _focusSelectionScope(widget) ||
        !_attackFocusPresentationAvailable) {
      return;
    }
    final request = Object();
    _merchantFocusRequest = request;
    final scope = _focusSelectionScope(widget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(Duration.zero, () {
        if (!mounted ||
            _merchantFocusRequest != request ||
            _merchantSelectionOpen ||
            _focusSelectionScope(widget) != scope ||
            !_attackFocusPresentationAvailable ||
            !controller.canStartMerchantSelection(previous.mode)) {
          return;
        }
        _cancelMerchantFocus();
        final focus = previous.mode == MerchantSelectionMode.tradeRoute
            ? _merchantRouteFocus
            : _merchantTravelFocus;
        if (focus.context != null && focus.canRequestFocus) {
          focus.requestFocus();
        }
      });
    });
  }

  void _cancelMerchantFocus() => _merchantFocusRequest = null;
}
