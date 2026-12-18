import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_unlock_inspector.dart';

final class ResearchUnlockList extends StatelessWidget {
  const ResearchUnlockList({required this.option, super.key});

  final ResearchOptionView option;

  @override
  Widget build(BuildContext context) {
    if (option.unlocks.isEmpty) return const SizedBox.shrink();
    final copy = ResearchCopy.of(context);
    final inspection = ResearchUnlockScope.of(context);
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
    return AonwButton(
      key: ValueKey((
        'research-unlock',
        option.technology,
        unlock.kind,
        unlock.target,
      )),
      variant: AonwButtonVariant.secondary,
      label: copy.unlock(unlock),
      icon: const Icon(Icons.info_outline),
      focusNode: inspection.focusNodeFor(location),
      onPressed: () => inspection.onInspect(location),
    );
  }
}
