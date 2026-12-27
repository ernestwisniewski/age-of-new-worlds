import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../diplomacy/presentation/diplomacy_copy.dart';
import '../../map/read_model/player_map_view.dart';
import 'empire_commitments.dart';
import 'empire_entity_rows.dart';

String empirePromiseDeadline(AonwLocalizations l10n, int turn, int due) {
  final timing = due > turn
      ? l10n.turnCountLabel(due - turn)
      : l10n.empirePromiseActive;
  return '${l10n.diplomacyPromiseDue(due)} · $timing';
}

List<Widget> empireCommitmentItems(
  BuildContext context, {
  required EmpireCommitments report,
  required PlayerMapView player,
  required int? movementUnitsPerPoint,
  required ValueChanged<String> onUnit,
  required ValueChanged<String>? onContact,
}) {
  final l10n = context.aonwL10n;
  final risks = report.withdrawals;
  final number = NumberFormat.decimalPattern(l10n.localeName);
  return [
    if (report.hasPromises) ...[
      _WithdrawalHint(urgent: risks.isNotEmpty),
      const SizedBox(height: AonwSpacing.sm),
      if (risks.isNotEmpty) ...[
        _heading('${l10n.unitsSection} · ${number.format(risks.length)}'),
        for (final risk in risks)
          EmpireUnitRow(
            summary: risk.unit,
            player: player,
            movementUnitsPerPoint: movementUnitsPerPoint,
            onUnit: onUnit,
            showSprite: true,
            warning: [
              risk.cities.join(', '),
              empirePromiseDeadline(l10n, player.turn, risk.due),
            ].join(' · '),
          ),
      ],
    ],
    _heading(l10n.empireByPartner),
    for (final partner in report.partners)
      _PartnerCard(
        key: ValueKey(('empire-partner', partner.contact.id)),
        player: player,
        partner: partner,
        onContact: onContact,
      ),
  ];
}

Widget _heading(String label) => Semantics(
  header: true,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
    child: Text(label, style: AonwTextStyles.cardTitle),
  ),
);

final class _WithdrawalHint extends StatelessWidget {
  const _WithdrawalHint({required this.urgent});
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final accent = urgent ? AonwColorTokens.warning : AonwColorTokens.info;
    return Container(
      padding: const EdgeInsets.all(AonwSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        border: Border.all(color: accent.withAlpha(96)),
        color: accent.withAlpha(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.md,
        children: [
          AonwToolbarIcon(
            urgent ? AonwToolbarIconData.warning : AonwToolbarIconData.info,
            color: accent,
            size: 20,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AonwSpacing.xs,
              children: [
                Text(
                  urgent
                      ? l10n.empireWithdrawalRisk
                      : l10n.empireWithdrawalClear,
                  style: AonwTextStyles.bodyStrong.copyWith(color: accent),
                ),
                Text(l10n.empireWithdrawalRule, style: AonwTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _PartnerCard extends StatelessWidget {
  const _PartnerCard({
    required this.player,
    required this.partner,
    required this.onContact,
    super.key,
  });

  final PlayerMapView player;
  final EmpirePartner partner;
  final ValueChanged<String>? onContact;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    final contact = partner.contact;
    final name = partner.name ?? l10n.undisclosedParticipant;
    return Container(
      margin: const EdgeInsets.only(bottom: AonwSpacing.sm),
      padding: const EdgeInsets.all(AonwSpacing.md),
      decoration: BoxDecoration(
        color: AonwColorTokens.card,
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        border: Border.all(color: AonwMapStyle.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.sm,
        children: [
          _headingRow(name, copy),
          for (final promise in partner.promises)
            _line(
              AonwToolbarIconData.hourglass,
              copy.name(promise.topic),
              empirePromiseDeadline(l10n, player.turn, promise.promiseDueTurn!),
            ),
          if (contact.hasTruce)
            _line(
              AonwToolbarIconData.defense,
              copy.name(contact.relation.status),
              contact.relation.statusExpiresOnTurn == null
                  ? null
                  : copy.expires(
                      contact.relation.statusExpiresOnTurn!,
                      currentTurn: player.turn,
                    ),
            ),
          for (final trade in contact.trades)
            _line(
              AonwToolbarIconData.commerce,
              copy.tradeFlow(trade, player.actorPlayerId),
              null,
            ),
        ],
      ),
    );
  }

  Widget _headingRow(String name, DiplomacyCopy copy) {
    final contact = partner.contact;
    return Row(
      spacing: AonwSpacing.sm,
      children: [
        Expanded(child: Text(name, style: AonwTextStyles.cardTitle)),
        if (partner.name != null && onContact != null)
          IconButton(
            key: ValueKey(('empire-contact', contact.id)),
            tooltip: '${copy.open} · $name',
            onPressed: () => onContact!(contact.id),
            icon: const AonwToolbarIcon(
              AonwToolbarIconData.diplomacy,
              size: 20,
              color: AonwColorTokens.brand,
            ),
          ),
      ],
    );
  }

  Widget _line(AonwToolbarIconData icon, String title, String? detail) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AonwSpacing.sm,
    children: [
      AonwToolbarIcon(icon, size: 17, color: AonwColorTokens.brand),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.xs,
          children: [
            Text(title, style: AonwTextStyles.bodyStrong),
            if (detail != null) Text(detail, style: AonwTextStyles.bodySmall),
          ],
        ),
      ),
    ],
  );
}
