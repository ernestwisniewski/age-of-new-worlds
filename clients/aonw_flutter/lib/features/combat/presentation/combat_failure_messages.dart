import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../application/combat_state.dart';

String combatFailureMessage(
  AonwLocalizations l10n,
  CombatFailureView failure,
) => l10n.unitActionFailure(
  'combatFailure${_upperFirst(failure.rejectionCode?.name ?? failure.code.name)}',
);

String _upperFirst(String value) =>
    '${value.substring(0, 1).toUpperCase()}${value.substring(1)}';

final class CombatFailureNotice extends StatelessWidget {
  const CombatFailureNotice({required this.failure, super.key});

  final CombatFailureView failure;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      spacing: 8,
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.warning,
          color: AonwColorTokens.warning,
          size: 18,
        ),
        Expanded(
          child: Text(
            combatFailureMessage(context.aonwL10n, failure),
            key: const ValueKey('combat-error'),
            style: AonwTextStyles.bodyStrong.copyWith(
              color: AonwColorTokens.warning,
            ),
          ),
        ),
      ],
    ),
  );
}
