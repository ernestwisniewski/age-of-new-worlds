import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../research/presentation/research_copy.dart';
import '../../research/presentation/technology_card_content.dart';
import '../../research/read_model/research_view.dart';

final class ProductionTechnologyRequirement extends StatelessWidget {
  const ProductionTechnologyRequirement({
    required this.option,
    required this.onClose,
    super.key,
  });

  final ResearchOptionView option;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return AonwPanel(
      key: const ValueKey('production-technology-requirement'),
      semanticLabel: copy.technology(option.technology),
      opaque: true,
      maxWidth: 560,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AonwIconButton(
              key: const ValueKey('close-production-requirement'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icons.arrow_back,
              autofocus: true,
              onPressed: onClose,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechnologyCardContent(option: option),
                  const SizedBox(height: AonwSpacing.md),
                  Text(copy.description(option.technology)),
                  if (option.prerequisites.isNotEmpty) ...[
                    const SizedBox(height: AonwSpacing.sm),
                    Text(
                      '${copy.text(ResearchText.prerequisites)}: '
                      '${option.prerequisites.map(copy.technology).join(', ')}',
                    ),
                  ],
                  if (option.blockedBy.isNotEmpty) ...[
                    const SizedBox(height: AonwSpacing.sm),
                    Text(
                      '${copy.text(ResearchText.blockedBy)}: '
                      '${option.blockedBy.map(copy.technology).join(', ')}',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
