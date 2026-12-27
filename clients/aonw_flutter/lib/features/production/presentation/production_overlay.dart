import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../audio/presentation/game_audio_actions.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../settings/presentation/client_settings_scope.dart';
import '../application/production_state.dart';
import '../read_model/production_details_view.dart';
import '../read_model/production_view.dart';
import 'production_change_dialog.dart';
import 'production_change_preview.dart';
import 'production_comparison_controls.dart';
import 'production_copy.dart';
import 'production_panel.dart';
import 'production_target_details.dart';

final class ProductionOverlay extends StatefulWidget {
  const ProductionOverlay({
    required this.state,
    required this.inventory,
    required this.cityName,
    required this.treasury,
    required this.enabled,
    required this.onAction,
    required this.onInspect,
    required this.onClose,
    this.turnCommand,
    this.returnButton,
    super.key,
  });

  final ProductionState state;
  final PlayerStrategicResourceInventoryView inventory;
  final String cityName;
  final int treasury;
  final bool enabled;
  final ValueChanged<ProductionActionView> onAction;
  final ValueChanged<ProductionTargetView?> onInspect;
  final VoidCallback onClose;
  final Widget? turnCommand;
  final Widget? returnButton;

  @override
  State<ProductionOverlay> createState() => _ProductionOverlayState();
}

final class _ProductionOverlayState extends State<ProductionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  late final Animation<double> _opacity;
  ProductionChangePreview? _change;
  ProductionDetailsView? _reference;
  bool _closing = false;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _opacity = _animation.drive(CurveTween(curve: Curves.easeOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion =
        ClientSettingsScope.settingsOf(context).reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion && _change != null) {
      if (_closing) {
        _clearChange();
      } else {
        _animation.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ProductionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_keepsComparison(oldWidget.state)) _reference = null;
    if (_change == null) return;
    // Options and their variant indices belong to a single recipient snapshot.
    if (!identical(oldWidget.state.options, widget.state.options) ||
        !identical(oldWidget.inventory, widget.inventory) ||
        !widget.state.catalogOpen ||
        widget.state.inspection != null ||
        !_canRequest) {
      _clearChange();
    }
  }

  bool _keepsComparison(ProductionState previous) {
    final state = widget.state;
    return identical(previous.options, state.options) &&
        state.catalogOpen &&
        state.inspection?.target is BuildingProductionTargetView &&
        !state.loading &&
        !state.commandPending;
  }

  bool get _canRequest =>
      widget.enabled && !widget.state.loading && !widget.state.commandPending;

  void _request(ProductionActionView action) {
    final options = widget.state.options;
    if (!_canRequest || _change != null || options == null) return;
    final preview = ProductionChangePreview.forAction(
      action,
      options,
      widget.inventory,
    );
    if (preview == null) return;
    if (!preview.requiresConfirmation) {
      widget.onAction(action);
      return;
    }
    setState(() => _change = preview);
    if (_reducedMotion) {
      _animation.value = 1;
    } else {
      unawaited(_animation.forward(from: 0));
    }
  }

  void _clearChange() {
    _animation.stop();
    _change = null;
    _closing = false;
  }

  void _closeChange(ProductionChangePreview preview) {
    if (!mounted || _closing || !identical(_change, preview)) return;
    if (_reducedMotion) {
      setState(_clearChange);
      return;
    }
    setState(() => _closing = true);
    // Invalidation or disposal cancels this ticker before the next recipient.
    unawaited(
      _animation.reverse().then<void>((_) {
        if (mounted && identical(_change, preview)) setState(_clearChange);
      }),
    );
  }

  void _confirm(ProductionChangePreview preview) {
    if (!mounted || _closing || !_canRequest || !identical(_change, preview)) {
      return;
    }
    _closeChange(preview);
    widget.onAction(preview.action);
  }

  Widget _confirmation(BuildContext context, ProductionChangePreview change) {
    final copy = ProductionCopy.of(context);
    String label(Map<MapResource, int> amounts, String separator) => amounts
        .entries
        .map((entry) => '${entry.value} ${copy.resource(entry.key)}')
        .join(separator);
    void cancel() => _closeChange(change);
    return MapGamepadRegion(
      section: MapHudSection.selectionActions,
      priority: MapGamepadPriority.modal,
      onCancel: cancel,
      scrollBeforeFocus: true,
      child: Stack(
        children: [
          FadeTransition(
            opacity: _opacity,
            child: ModalBarrier(
              color: Colors.black54,
              semanticsLabel: MaterialLocalizations.of(
                context,
              ).modalBarrierDismissLabel,
              onDismiss: cancel,
            ),
          ),
          SafeArea(
            child: Center(
              child: AbsorbPointer(
                absorbing: _closing,
                child: FadeTransition(
                  key: const ValueKey('production-change-fade'),
                  opacity: _opacity,
                  child: ProductionChangeDialog(
                    cityName: widget.cityName,
                    options: widget.state.options!,
                    target: change.target!,
                    released: label(change.released, ' + '),
                    allocated: label(change.allocated, ' + '),
                    freeAfter: label(change.freeAfter, ' · '),
                    onConfirm: () => _confirm(change),
                    onCancel: cancel,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    void close() {
      if (widget.state.commandPending) return;
      context.playGameSound(GameSoundCue.uiPanelClose);
      widget.onClose();
    }

    final details = _details(context);
    if (!widget.state.catalogOpen && details != null) return details;
    final inline = details?.inline ?? false;
    return Stack(
      fit: StackFit.expand,
      children: [
        ProductionBackground(
          covered: (details != null && !inline) || _change != null,
          child: _catalog(context, close, inline ? details : null),
        ),
        if (_change case final change?) _confirmation(context, change),
        if (details != null && !inline) details,
      ],
    );
  }

  ProductionTargetDetails? _details(BuildContext context) {
    final state = widget.state;
    final inspection = state.inspection;
    if (inspection == null) return null;
    return ProductionTargetDetails(
      key: _reference == null ? null : ValueKey(inspection.correlationId),
      inspection: inspection,
      comparison: _comparisonControls(state),
      active: state.options?.isCurrent(inspection.target) ?? false,
      inline:
          state.catalogOpen &&
          state.options != null &&
          !state.loading &&
          MediaQuery.orientationOf(context) == Orientation.landscape,
      onClose: () => widget.onInspect(null),
      onRetry: () => widget.onInspect(inspection.target),
    );
  }

  Widget? _comparisonControls(ProductionState state) {
    final current = comparableBuilding(state);
    if (current == null) return null;
    return ProductionComparisonControls(
      current: current,
      reference: _reference,
      options: state.options!,
      onSelect: (target) {
        // Inspecting a second building never starts or replaces production.
        setState(() => _reference ??= current);
        widget.onInspect(target);
      },
      onClear: () => setState(() => _reference = null),
    );
  }

  Widget _catalog(BuildContext context, VoidCallback close, Widget? details) =>
      MapGamepadRegion(
        section: MapHudSection.selectionActions,
        priority: MapGamepadPriority.modal,
        allowsTurnNavigation: widget.turnCommand != null,
        onCancel: close,
        child: Stack(
          children: [
            ModalBarrier(
              color: Colors.black54,
              dismissible: !widget.state.commandPending,
              onDismiss: details == null ? close : () => widget.onInspect(null),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: widget.turnCommand == null ? 0 : 64,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AonwSpacing.md),
                    child: SizedBox(
                      width: 760,
                      height: MediaQuery.sizeOf(context).height * 0.82,
                      child: AonwModalSurface(
                        key: const ValueKey('production-modal'),
                        child: ProductionPanel(
                          catalogOverlay: details,
                          returnButton: widget.returnButton,
                          state: widget.state,
                          cityName: widget.cityName,
                          treasury: widget.treasury,
                          enabled: widget.enabled,
                          onAction: _request,
                          onInspect: widget.onInspect,
                          onClose: close,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.turnCommand case final command? when details == null)
              Positioned.fill(child: command),
          ],
        ),
      );
}
