import 'package:flutter/material.dart';

import 'aonw_tokens.dart';

/// Keep the label visible for filled values and use the theme's focus and error states.
InputDecoration aonwDialogField(String label) => InputDecoration(
  labelText: label,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  filled: true,
  fillColor: AonwColorTokens.chipSurface.withAlpha(120),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AonwRadii.button),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AonwRadii.button),
    borderSide: BorderSide(color: AonwColorTokens.brand.withAlpha(104)),
  ),
);
