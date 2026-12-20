import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';

/// The flat copper rule separates sections without nesting another frame.
final class DiplomacySectionHeading extends StatelessWidget {
  const DiplomacySectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.only(top: 10),
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(color: AonwColorTokens.copper.withAlpha(110)),
      ),
    ),
    child: Semantics(
      header: true,
      child: Text(title, style: AonwTextStyles.sectionHeader),
    ),
  );
}
