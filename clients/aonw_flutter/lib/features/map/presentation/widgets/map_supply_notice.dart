import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../l10n/l10n.dart';
import '../../read_model/player_map_view.dart';

/// Groups supply transitions for surviving units of the current recipient.
final class MapSupplyNotice extends StatefulWidget {
  const MapSupplyNotice({
    required this.player,
    required this.session,
    required this.blocked,
    required this.reset,
    super.key,
  });

  final PlayerMapView player;
  final Object session;
  final bool blocked;
  final bool reset;

  @override
  State<MapSupplyNotice> createState() => _MapSupplyNoticeState();
}

final class _MapSupplyNoticeState extends State<MapSupplyNotice> {
  late PlayerMapView _previous;
  final _changes = <String, bool>{};
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _previous = widget.player;
  }

  @override
  void didUpdateWidget(MapSupplyNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_resetRequired(oldWidget)) {
      _dismiss();
      _previous = widget.player;
      return;
    }
    // Never replay a notice already delivered before a modal interrupted it.
    if (widget.blocked && _timer != null) _dismiss();
    if (widget.player.stamp.revision > _previous.stamp.revision) {
      _recordChanges();
      _previous = widget.player;
    }
    if (!widget.blocked && _changes.isNotEmpty) {
      _timer ??= Timer(const Duration(seconds: 4), () {
        if (mounted) setState(_dismiss);
      });
    }
  }

  bool _resetRequired(MapSupplyNotice oldWidget) {
    final current = widget.player;
    return widget.reset ||
        oldWidget.reset ||
        !identical(widget.session, oldWidget.session) ||
        current.actorPlayerId != _previous.actorPlayerId ||
        current.stamp.mapHash != _previous.stamp.mapHash ||
        current.stamp.rulesetHash != _previous.stamp.rulesetHash ||
        current.stamp.revision < _previous.stamp.revision;
  }

  void _recordChanges() {
    final player = widget.player;
    _changes.removeWhere((id, _) => player.controlledUnitById(id) == null);
    for (final unit in player.units) {
      if (unit.ownerPlayerId != player.actorPlayerId) continue;
      final before = _previous.controlledUnitById(unit.id);
      if (before == null || before.hasArmySupply == unit.hasArmySupply) {
        continue;
      }
      // A new announcement replaces the visible one. While blocked, opposite
      // changes to the same unit cancel before the player sees either one.
      if (_timer != null) _dismiss();
      if (_changes.remove(unit.id) == null) {
        _changes[unit.id] = unit.hasArmySupply;
      }
    }
    if (_changes.isEmpty) _dismiss();
  }

  void _dismiss() {
    _timer?.cancel();
    _timer = null;
    _changes.clear();
  }

  @override
  void dispose() {
    _dismiss();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.blocked || _changes.isEmpty) return const SizedBox.shrink();
    final restored = _changes.values.where((supplied) => supplied).length;
    final lost = _changes.length - restored;
    final l10n = context.aonwL10n;
    final labels = [
      if (lost > 0) (l10n.unitSupplyLost(lost), AonwColorTokens.warning),
      if (restored > 0)
        (l10n.unitSupplyRestored(restored), AonwColorTokens.successLight),
    ];
    final size = MediaQuery.sizeOf(context);
    return IgnorePointer(
      child: SafeArea(
        minimum: const EdgeInsets.all(AonwSpacing.md),
        child: Align(
          alignment: Alignment(0, size.height < 480 ? -.25 : -.55),
          child: AonwHudSurface(
            key: const ValueKey('map-supply-notice'),
            accent: labels.first.$2,
            maxWidth: 420,
            padding: const EdgeInsets.symmetric(
              horizontal: AonwSpacing.md,
              vertical: AonwSpacing.sm,
            ),
            liveRegion: true,
            semanticLabel: labels.map((label) => label.$1).join('\n'),
            child: ExcludeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AonwSpacing.lg,
                runSpacing: AonwSpacing.xs,
                children: [
                  for (final (label, color) in labels)
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AonwTextStyles.bodyStrong.copyWith(
                        fontSize: 14,
                        color: MediaQuery.highContrastOf(context)
                            ? Theme.of(context).colorScheme.onSurface
                            : color,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
