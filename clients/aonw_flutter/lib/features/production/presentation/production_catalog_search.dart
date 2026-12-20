import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import 'production_copy.dart';

final class ProductionCatalogSearch extends StatelessWidget {
  const ProductionCatalogSearch({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        top: AonwSpacing.sm,
        bottom: AonwSpacing.xs,
      ),
      child: TextField(
        key: const ValueKey('production-search'),
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: (_) => FocusScope.of(context).nextFocus(),
        style: AonwTextStyles.bodyStrong,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          labelText: copy.text(ProductionText.search),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('production-clear-search'),
                  tooltip: copy.text(ProductionText.clearSearch),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                  icon: const Icon(Icons.clear),
                ),
        ),
      ),
    );
  }
}
