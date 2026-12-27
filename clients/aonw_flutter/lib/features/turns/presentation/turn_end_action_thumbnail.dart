part of 'turn_hud.dart';

abstract final class _TurnActionCopy {
  static String label(
    AonwLocalizations l10n,
    PendingTurnActionView target,
    PlayerMapView? recipient,
  ) => switch (target) {
    PendingUnitTurnActionView(:final unitId) =>
      _unitLabel(l10n, recipient?.controlledUnitById(unitId)) ??
          l10n.turnActionUnitKind,
    PendingCityProductionTurnActionView(:final cityId) => switch (recipient
        ?.controlledCityById(cityId)) {
      final city? => l10n.turnActionCityProductionLabel(city.name),
      null => l10n.turnChooseProduction,
    },
    PendingResearchTurnActionView() => l10n.turnActionResearchLabel,
  };

  static String? _unitLabel(AonwLocalizations l10n, VisibleUnitView? unit) {
    if (unit == null) return null;
    final kind = l10n.presentationName(unit.kind.name);
    return unit.name.isEmpty || unit.name == kind
        ? kind
        : '${unit.name} · $kind';
  }

  static String kind(AonwLocalizations l10n, PendingTurnActionView target) =>
      switch (target) {
        PendingUnitTurnActionView(withdrawalDue: final due?) =>
          l10n.turnActionWithdrawalDue(due),
        PendingUnitTurnActionView(seesForeignUnit: true) =>
          l10n.turnActionForeignContact,
        PendingUnitTurnActionView() => l10n.turnActionAwaitingOrders,
        PendingCityProductionTurnActionView() =>
          l10n.turnActionCityProductionKind,
        PendingResearchTurnActionView() => l10n.turnActionResearchKind,
      };

  static SpriteFrameId? frame(
    PendingTurnActionView target,
    PlayerMapView? recipient,
  ) => switch (target) {
    PendingUnitTurnActionView(:final unitId) => switch (recipient
        ?.controlledUnitById(unitId)) {
      final unit? => MapSpriteCatalog.idleUnitSequence(unit.kind).frame(0),
      null => null,
    },
    PendingCityProductionTurnActionView(:final cityId) => switch (recipient
        ?.controlledCityById(cityId)) {
      final city? => MapSpriteCatalog.city(city),
      null => null,
    },
    PendingResearchTurnActionView() => null,
  };
}

final class _TurnActionThumbnail extends StatelessWidget {
  const _TurnActionThumbnail({
    required this.target,
    required this.recipient,
    required this.compact,
    required this.foreground,
    this.menu = false,
  });

  final PendingTurnActionView target;
  final PlayerMapView? recipient;
  final bool compact;
  final Color foreground;
  final bool menu;

  @override
  Widget build(BuildContext context) {
    final city = target is PendingCityProductionTurnActionView;
    final size = _imageSize;
    if (target case PendingUnitTurnActionView(
      :final unitId,
    ) when AonwHudFrame.reservesMenu(context)) {
      final unit = recipient?.controlledUnitById(unitId);
      if (unit != null) return _portrait(unit, size);
    }
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: ClipRect(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: _maskStops,
                colors: _maskColors,
              ).createShader(bounds),
              child: Align(
                alignment: Alignment.centerRight,
                child: Transform.translate(
                  offset: city && menu
                      ? Offset.zero
                      : Offset(compact ? 8 : 10, menu ? -7 : 0),
                  child: OverflowBox(
                    alignment: Alignment.centerRight,
                    maxHeight: size,
                    maxWidth: size,
                    child: _image(context, size),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Translate the masked portrait as one layer. The menu clips its contents
  // to the segment before applying the gradient over the visible width.
  Widget _portrait(VisibleUnitView unit, double size) => Positioned.fill(
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.centerRight,
          child: Transform.translate(
            offset: Offset(compact ? 8 : 10, menu ? (compact ? -5 : -7) : 0),
            child: SizedBox(
              width: menu ? double.infinity : (compact ? 82 : 94),
              height: double.infinity,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: menu ? _maskStops : _defaultStops,
                  colors: menu ? _maskColors : _defaultColors,
                ).createShader(bounds),
                child: Align(
                  alignment: menu ? Alignment.topRight : Alignment.centerRight,
                  child: AonwUnitPortrait(
                    key: ValueKey((
                      'turn-action-thumbnail',
                      target.runtimeType,
                    )),
                    sequence: MapSpriteCatalog.idleUnitSequence(unit.kind),
                    size: size,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double get _imageSize {
    if (target is PendingCityProductionTurnActionView && menu) return 49.92;
    final base = menu ? (compact ? 54.6 : 65.8) : (compact ? 58.0 : 70.0);
    if (target case PendingUnitTurnActionView(:final unitId)) {
      return base * _unitScale(recipient?.controlledUnitById(unitId)?.kind);
    }
    return base;
  }

  static const _unitScales = {
    VisibleUnitKind.rifleman: 1.04,
    VisibleUnitKind.reconPlane: 1.04,
    VisibleUnitKind.catapult: 1.06,
    VisibleUnitKind.heavyInfantry: 1.06,
    VisibleUnitKind.warrior: 1.10,
    VisibleUnitKind.archer: 1.10,
    VisibleUnitKind.settler: 1.10,
    VisibleUnitKind.spearman: 1.10,
    VisibleUnitKind.cavalry: 1.10,
    VisibleUnitKind.warship: 1.10,
    VisibleUnitKind.commander: 1.14,
    VisibleUnitKind.scoutShip: 1.14,
  };

  static double _unitScale(VisibleUnitKind? kind) => _unitScales[kind] ?? 1;

  List<double> get _maskStops => switch (target) {
    PendingUnitTurnActionView() => const [0.0, 0.18, 0.42, 0.66, 0.86, 1.0],
    PendingCityProductionTurnActionView() => const [
      0.0,
      0.22,
      0.48,
      0.72,
      0.9,
      1.0,
    ],
    PendingResearchTurnActionView() => _defaultStops,
  };

  List<Color> get _maskColors => switch (target) {
    PendingUnitTurnActionView() => const [
      Colors.transparent,
      Color(0x04FFFFFF),
      Color(0x1CFFFFFF),
      Color(0x68FFFFFF),
      Color(0xB8FFFFFF),
      Color(0xD9FFFFFF),
    ],
    PendingCityProductionTurnActionView() => const [
      Colors.transparent,
      Color(0x08FFFFFF),
      Color(0x30FFFFFF),
      Color(0x88FFFFFF),
      Color(0xC8FFFFFF),
      Color(0xD9FFFFFF),
    ],
    PendingResearchTurnActionView() => _defaultColors,
  };

  static const _defaultStops = [0.0, 0.05, 0.14, 0.28, 0.48, 1.0];
  static const _defaultColors = [
    Colors.transparent,
    Color(0x30FFFFFF),
    Color(0x90FFFFFF),
    Color(0xC8FFFFFF),
    Color(0xD9FFFFFF),
    Color(0xD9FFFFFF),
  ];

  Widget _image(BuildContext context, double size) {
    final frame = _TurnActionCopy.frame(target, recipient);
    if (frame != null) {
      return AonwSpriteThumbnail(
        key: ValueKey(('turn-action-thumbnail', target.runtimeType)),
        frame: frame,
        size: size,
        fit: target is PendingCityProductionTurnActionView
            ? BoxFit.cover
            : BoxFit.contain,
      );
    }
    return target is PendingResearchTurnActionView
        ? AonwToolbarIcon(
            AonwToolbarIconData.science,
            key: const ValueKey('turn-action-thumbnail-research'),
            size: size * 0.5,
            color: foreground,
          )
        : const SizedBox.shrink();
  }
}
