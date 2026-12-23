import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';
import 'combat_confirmation.dart';
import 'combat_failure_messages.dart';
import 'combat_forecast_card.dart';

final class CombatPanel extends StatelessWidget {
  const CombatPanel({
    required this.state,
    required this.onConfirm,
    required this.onCityConquestAction,
    this.showConfirmation = true,
    this.inDialog = false,
    super.key,
  });

  final CombatState state;
  final VoidCallback onConfirm;
  final ValueChanged<CityConquestActionView>? onCityConquestAction;
  final bool showConfirmation;
  final bool inDialog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final panel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (inDialog)
          CombatSectionTitle(
            icon: AonwToolbarIconData.info,
            title: l10n.combatPreviewAdvantageTitle,
          )
        else ...[
          const SizedBox(height: AonwSpacing.md),
          Text(
            l10n.turnText('combatTitle'),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
        const SizedBox(height: AonwSpacing.sm),
        AnimatedSwitcher(
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 160),
          child: _content(context),
        ),
        if (state.failure case final failure?) ...[
          const SizedBox(height: AonwSpacing.sm),
          Text(
            combatFailureMessage(l10n, failure),
            key: const ValueKey('combat-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
    if (!inDialog) return panel;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(132),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AonwColorTokens.brand.withAlpha(85)),
      ),
      child: DefaultTextStyle(style: AonwTextStyles.bodyStrong, child: panel),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.aonwL10n;
    if (state.loading) {
      return Padding(
        key: const ValueKey('combat-loading'),
        padding: const EdgeInsets.only(top: AonwSpacing.xs),
        child: AonwProgressIndicator(
          semanticLabel: l10n.turnText('combatLoading'),
          compact: true,
        ),
      );
    }
    final execution = state.lastExecution;
    if (execution != null) {
      return _CombatResult(
        key: const ValueKey('combat-result'),
        value: execution,
      );
    }
    final preview = state.preview;
    if (preview == null) return const SizedBox.shrink();
    return _CombatPreview(
      key: const ValueKey('combat-preview'),
      state: state,
      preview: preview,
      onConfirm: onConfirm,
      onCityConquestAction: onCityConquestAction,
      showConfirmation: showConfirmation,
      inDialog: inDialog,
    );
  }
}

final class _CombatPreview extends StatelessWidget {
  const _CombatPreview({
    required this.state,
    required this.preview,
    required this.onConfirm,
    required this.onCityConquestAction,
    this.showConfirmation = true,
    this.inDialog = false,
    super.key,
  });

  final CombatState state;
  final CombatPreviewView preview;
  final VoidCallback onConfirm;
  final ValueChanged<CityConquestActionView>? onCityConquestAction;
  final bool showConfirmation;
  final bool inDialog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final retaliation = preview.retaliationDamageMin == null
        ? l10n.turnText('combatNone')
        : '${preview.retaliationDamageMin}–${preview.retaliationDamageMax}';
    String stats(String role, CombatStatsView side) =>
        '$role: ${l10n.eventCombatStatAttack} ${side.attack}, '
        '${l10n.eventCombatStatDefense} ${side.defense}, '
        '${l10n.eventCombatStatRange} ${side.range}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: inDialog ? 4 : AonwSpacing.sm,
      children: [
        if (inDialog) ...[
          _line(stats(l10n.combatAttackerLabel, preview.attacker)),
          _line(stats(l10n.combatDefenderLabel, preview.defender)),
          _line('${l10n.turnText('combatDistance')}: ${preview.distance}'),
          ..._modifiers(l10n),
        ] else ...[
          Text('${l10n.turnText('combatTarget')}: ${preview.target.id}'),
          Text('${l10n.turnText('combatDistance')}: ${preview.distance}'),
          Text(
            '${l10n.turnText('combatOutgoing')}: '
            '${preview.outgoingDamageMin}–${preview.outgoingDamageMax}',
          ),
          Text('${l10n.turnText('combatRetaliation')}: $retaliation'),
        ],
        if (preview.target.kind == CombatTargetKindView.city)
          _cityChoice(context),
        if (showConfirmation)
          CombatConfirmation(state: state, onConfirm: onConfirm),
        if (state.commandPending)
          AonwProgressIndicator(
            semanticLabel: l10n.turnText('combatExecuting'),
            compact: true,
          ),
      ],
    );
  }

  List<Widget> _modifiers(AonwLocalizations l10n) => [
    if (preview.attacker.modifiers.isEmpty &&
        preview.defender.modifiers.isEmpty)
      _line(l10n.combatPreviewNoSourcesLine),
    for (final modifier in preview.attacker.modifiers)
      _modifier(l10n, l10n.combatAttackerLabel, modifier),
    for (final modifier in preview.defender.modifiers)
      _modifier(l10n, l10n.combatDefenderLabel, modifier),
  ];

  Widget _modifier(
    AonwLocalizations l10n,
    String role,
    CombatModifierView modifier,
  ) {
    final stat = switch (modifier.target) {
      CombatStatTargetView.attack => l10n.eventCombatStatAttack,
      CombatStatTargetView.defense => l10n.eventCombatStatDefense,
      CombatStatTargetView.hitPoints => l10n.eventCombatStatHp,
    };
    final source = l10n.combatModifierSource(modifier.kind.name);
    final delta = modifier.delta;
    return _line(
      '$role · $source: $stat ${delta > 0 ? '+' : ''}$delta',
      accent: delta > 0
          ? AonwColorTokens.success
          : delta < 0
          ? AonwColorTokens.danger
          : null,
    );
  }

  Widget _line(String text, {Color? accent}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 7, right: 7),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: AonwColorTokens.textPrimary.withAlpha(220),
            shape: const CircleBorder(),
          ),
          child: const SizedBox.square(dimension: 4),
        ),
      ),
      Expanded(
        child: Text(
          text,
          style: AonwTextStyles.bodySmall.copyWith(
            color: accent ?? AonwColorTokens.textPrimary,
            height: 1.18,
          ),
        ),
      ),
    ],
  );

  Widget _cityChoice(BuildContext context) {
    final l10n = context.aonwL10n;
    final choose = onCityConquestAction;
    Widget option(CityConquestActionView value) {
      final selected = state.cityConquestAction == value;
      final destroy = value == CityConquestActionView.destroy;
      return Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AonwRadii.button),
            color: !selected
                ? null
                : destroy
                ? AonwColorTokens.dangerSubtle
                : AonwColorTokens.brandDark.withAlpha(100),
          ),
          child: AonwButton(
            label: l10n.turnText(destroy ? 'combatDestroy' : 'combatCapture'),
            icon: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
            ),
            variant: AonwButtonVariant.secondary,
            onPressed: state.commandPending || choose == null
                ? null
                : () {
                    if (!selected) choose(value);
                  },
          ),
        ),
      );
    }

    // Let each choice grow to fit a wrapped translation at large text sizes.
    final capture = option(CityConquestActionView.capture);
    final destroy = option(CityConquestActionView.destroy);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(360)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [capture, destroy],
            );
          }
          return Row(
            spacing: 8,
            children: [
              Expanded(child: capture),
              Expanded(child: destroy),
            ],
          );
        },
      ),
    );
  }
}

final class _CombatResult extends StatelessWidget {
  const _CombatResult({required this.value, super.key});

  final CombatExecutionView value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final outcome = value.outcome;
    return Semantics(
      key: const ValueKey('combat-result-semantics'),
      liveRegion: true,
      label: l10n.turnText('combatResolved'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          Text(l10n.turnText('combatResolved')),
          Text(
            '${l10n.turnText('combatOutgoing')}: '
            '${outcome.outgoingDamage}; '
            '${l10n.turnText('combatRetaliation')}: '
            '${outcome.retaliationDamage}',
          ),
          Text(
            '${l10n.turnText('combatAttackerHp')}: '
            '${outcome.attackerHitPoints}; '
            '${l10n.turnText('combatDefenderHp')}: '
            '${outcome.defenderHitPoints}',
          ),
          for (final event in value.events)
            Text(
              l10n.turnText('combatEvent${_upperFirst(event.name)}'),
              key: ValueKey(('combat-event', value.revision, event.index)),
            ),
        ],
      ),
    );
  }
}

String _upperFirst(String value) =>
    '${value.substring(0, 1).toUpperCase()}${value.substring(1)}';
