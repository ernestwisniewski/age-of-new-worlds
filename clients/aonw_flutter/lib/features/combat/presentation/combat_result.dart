part of 'combat_panel.dart';

/// Uses only the execution snapshot. An eliminated unit may no longer be on
/// the map, and a captured city may already have a different owner.
final class _CombatResult extends StatelessWidget {
  const _CombatResult({required this.value, super.key});

  final CombatExecutionView value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final outcome = value.outcome;
    final retaliation = value.defenderRetaliated
        ? '${outcome.retaliationDamage}'
        : l10n.turnText('combatNone');
    return Semantics(
      key: const ValueKey('combat-result-semantics'),
      liveRegion: true,
      label: l10n.turnText('combatResolved'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _health(),
          Text(
            '${l10n.turnText('combatOutgoing')}: ${outcome.outgoingDamage}',
            style: AonwTextStyles.bodyStrong,
          ),
          Text(
            '${l10n.turnText('combatRetaliation')}: $retaliation',
            style: AonwTextStyles.bodyStrong,
          ),
          const Divider(height: 1, color: AonwColorTokens.chipSurfaceDim),
          for (final (index, event) in value.events.indexed)
            _event(l10n, index, event),
        ],
      ),
    );
  }

  Widget _health() => LayoutBuilder(
    builder: (context, bounds) {
      final stacked =
          bounds.maxWidth < MediaQuery.textScalerOf(context).scale(240);
      final sides = [
        _side(context.aonwL10n, attacker: true, stacked: stacked),
        _side(context.aonwL10n, attacker: false, stacked: stacked),
      ];
      if (stacked) return Column(spacing: 8, children: sides);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [for (final side in sides) Expanded(child: side)],
      );
    },
  );

  Widget _side(
    AonwLocalizations l10n, {
    required bool attacker,
    required bool stacked,
  }) {
    final outcome = value.outcome;
    final stats = attacker ? value.preview.attacker : value.preview.defender;
    final hp = attacker ? outcome.attackerHitPoints : outcome.defenderHitPoints;
    final defeated = attacker ? outcome.attackerKilled : outcome.defenderKilled;
    final ring = CombatHealthRing(
      key: ValueKey(
        attacker ? 'combat-attacker-after' : 'combat-defender-after',
      ),
      attacker: attacker,
      // Overkill can produce a negative raw HP total in the execution.
      hitPoints: defeated ? 0 : hp,
      maximum: stats.hitPoints,
      size: stacked ? 64 : 76,
      accent: _healthAccent(attacker: attacker, defeated: defeated),
    );
    final label = Text(
      attacker ? l10n.combatAttackerLabel : l10n.combatDefenderLabel,
      style: AonwTextStyles.bodyStrong,
      textAlign: stacked ? TextAlign.start : TextAlign.center,
    );
    if (stacked) {
      return Row(
        spacing: 10,
        children: [
          ring,
          Expanded(child: label),
        ],
      );
    }
    return Column(spacing: 6, children: [ring, label]);
  }

  Color? _healthAccent({required bool attacker, required bool defeated}) {
    if (defeated) {
      return Color.lerp(
        AonwColorTokens.danger,
        AonwColorTokens.textBright,
        .45,
      );
    }
    if (!attacker && value.outcome.defenderRetreat != null) {
      return AonwColorTokens.warning;
    }
    return null;
  }

  Widget _event(AonwLocalizations l10n, int index, CombatEventKindView event) {
    final icon = switch (event) {
      CombatEventKindView.cityAttacked ||
      CombatEventKindView.unitAttacked => AonwToolbarIconData.attack,
      CombatEventKindView.combatResolved => AonwToolbarIconData.checkCircle,
      CombatEventKindView.unitGainedExperience => AonwToolbarIconData.growth,
      CombatEventKindView.unitKilled ||
      CombatEventKindView.cityDestroyed => AonwToolbarIconData.close,
      CombatEventKindView.unitRetreated => AonwToolbarIconData.move,
      CombatEventKindView.cityCaptured => AonwToolbarIconData.flag,
      CombatEventKindView.diplomaticScoreChanged =>
        AonwToolbarIconData.diplomacy,
    };
    return Row(
      // Both units can gain experience in a single exchange.
      key: ValueKey(('combat-event', value.revision, index)),
      spacing: 8,
      children: [
        AonwToolbarIcon(icon, size: 15, color: AonwColorTokens.brand),
        Expanded(
          child: Text(
            l10n.turnText(
              'combatEvent${event.name[0].toUpperCase()}${event.name.substring(1)}',
            ),
            style: AonwTextStyles.bodySmall,
          ),
        ),
      ],
    );
  }
}
