import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_unlock_inspector.dart';

final class ResearchUnlockList extends StatelessWidget {
  const ResearchUnlockList({
    required this.option,
    this.compact = false,
    super.key,
  });

  final ResearchOptionView option;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (option.unlocks.isEmpty) return const SizedBox.shrink();
    final copy = ResearchCopy.of(context);
    final inspection = ResearchUnlockScope.of(context);
    if (compact) {
      return Wrap(
        spacing: 4,
        children: [
          for (final unlock in option.unlocks)
            _button(copy, inspection, unlock),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AonwSpacing.sm),
        Text(copy.text(ResearchText.unlocks)),
        for (final unlock in option.unlocks)
          Padding(
            padding: const EdgeInsets.only(top: AonwSpacing.xs),
            child: _button(copy, inspection, unlock),
          ),
      ],
    );
  }

  Widget _button(
    ResearchCopy copy,
    ResearchUnlockScope inspection,
    TechnologyUnlockView unlock,
  ) {
    final ResearchUnlockLocation location = (
      technology: option.technology,
      kind: unlock.kind,
      target: unlock.target,
      fromDetails: false,
    );
    final key = ValueKey((
      'research-unlock',
      option.technology,
      unlock.kind,
      unlock.target,
    ));
    final node = inspection.focusNodeFor(location);
    void open() => inspection.onInspect(location);
    if (compact) {
      return TextButton(
        key: key,
        focusNode: node,
        onPressed: open,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          minimumSize: const Size(AonwSizes.minimumInteractive, 36),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          backgroundColor: AonwColorTokens.scienceAccent.withAlpha(24),
          foregroundColor: AonwColorTokens.textBright,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: AonwTextStyles.commandLabel,
        ),
        child: Text(
          copy.unlockName(unlock),
          semanticsLabel: copy.unlock(unlock),
        ),
      );
    }
    return AonwButton(
      key: key,
      variant: AonwButtonVariant.secondary,
      label: copy.unlock(unlock),
      icon: const Icon(Icons.info_outline),
      focusNode: node,
      onPressed: open,
    );
  }
}
