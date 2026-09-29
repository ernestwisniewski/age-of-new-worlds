import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';

/// The same research facts in the tree, catalog and inspection. It intentionally
/// owns no command callback; inspecting a technology cannot start research.
final class TechnologyCardContent extends StatelessWidget {
  const TechnologyCardContent({
    required this.option,
    this.compact = false,
    this.turnsRemaining,
    this.showUnlocks = true,
    super.key,
  });

  final ResearchOptionView option;
  final bool compact;
  final bool showUnlocks;

  /// An estimate supplied by the recipient projection, never derived here.
  final int? turnsRemaining;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(context, copy),
        const SizedBox(height: AonwSpacing.sm),
        Text(
          copy.availability(option.availability),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AonwSpacing.xs),
        Text(_progress(copy, option), style: theme.textTheme.bodySmall),
        const SizedBox(height: AonwSpacing.xs),
        LinearProgressIndicator(
          value: option.effectiveCost <= 0
              ? 0
              : (option.progress / option.effectiveCost).clamp(0.0, 1.0),
          minHeight: 3,
          color: _stateColor(theme.colorScheme, option.availability),
          semanticsLabel: _progress(copy, option),
        ),
        if (turnsRemaining case final turns?) ...[
          const SizedBox(height: AonwSpacing.xs),
          Text(
            copy.recommendationTurns(turns),
            style: theme.textTheme.bodySmall,
          ),
        ],
        if (showUnlocks && option.unlocks.isNotEmpty) ...[
          const SizedBox(height: AonwSpacing.sm),
          Text(
            _unlocks(copy, option),
            style: theme.textTheme.bodySmall,
            maxLines: compact ? 3 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
          ),
        ],
      ],
    );
  }

  Widget _header(BuildContext context, ResearchCopy copy) => LayoutBuilder(
    builder: (context, constraints) {
      final title = Text(
        copy.technology(option.technology),
        style: Theme.of(context).textTheme.titleMedium,
      );
      final artwork = ExcludeSemantics(
        child: AonwSpriteThumbnail(
          frame: SpriteFrameId('technology.${option.technology.name}'),
          size: _artworkSize,
        ),
      );
      final status = ExcludeSemantics(
        child: Icon(
          _stateIcon(option.availability),
          size: _stateIconSize,
          color: _stateColor(
            Theme.of(context).colorScheme,
            option.availability,
          ),
        ),
      );
      if (!_wideHeader(context, constraints.maxWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [artwork, const Spacer(), status]),
            const SizedBox(height: AonwSpacing.xs),
            title,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          artwork,
          const SizedBox(width: AonwSpacing.sm),
          Expanded(child: title),
          const SizedBox(width: AonwSpacing.xs),
          status,
        ],
      );
    },
  );
}

const _artworkSize = 40.0;
const _stateIconSize = 18.0;

bool _wideHeader(BuildContext context, double width) =>
    width >= 280 * math.max(1, MediaQuery.textScalerOf(context).scale(14) / 14);

String _progress(ResearchCopy copy, ResearchOptionView option) =>
    '${copy.text(ResearchText.progress)}: ${option.progress} / ${option.effectiveCost}';

String _unlocks(ResearchCopy copy, ResearchOptionView option) =>
    '${copy.text(ResearchText.unlocks)}: ${option.unlocks.map(copy.unlock).join(', ')}';

IconData _stateIcon(TechnologyAvailabilityView state) => switch (state) {
  TechnologyAvailabilityView.unlocked => Icons.check_circle_outline,
  TechnologyAvailabilityView.active => Icons.science_outlined,
  TechnologyAvailabilityView.available => Icons.radio_button_unchecked,
  TechnologyAvailabilityView.lockedByPrerequisites => Icons.lock_outline,
  TechnologyAvailabilityView.lockedByTechnology => Icons.block,
};

Color _stateColor(ColorScheme colors, TechnologyAvailabilityView state) =>
    switch (state) {
      TechnologyAvailabilityView.unlocked => colors.tertiary,
      TechnologyAvailabilityView.active => colors.secondary,
      TechnologyAvailabilityView.available => colors.primary,
      _ => colors.onSurfaceVariant,
    };

/// The graph needs bounds before laying out edges. Measure the same text and
/// spacings as the compact content, including the user's text scale.
double technologyCardContentHeight(
  BuildContext context,
  ResearchOptionView option,
  double width, {
  int? turnsRemaining,
}) {
  final copy = ResearchCopy.of(context);
  final theme = Theme.of(context).textTheme;
  double height(String text, TextStyle? style, double width, {int? maxLines}) =>
      _textHeight(context, text, style, width, maxLines: maxLines);

  final wide = _wideHeader(context, width);
  final titleWidth = wide
      ? width - _artworkSize - _stateIconSize - AonwSpacing.sm - AonwSpacing.xs
      : width;
  final titleHeight = height(
    copy.technology(option.technology),
    theme.titleMedium,
    titleWidth,
  );
  final headerHeight = wide
      ? math.max(_artworkSize, titleHeight)
      : _artworkSize + AonwSpacing.xs + titleHeight;
  return headerHeight +
      AonwSpacing.sm +
      height(copy.availability(option.availability), theme.bodySmall, width) +
      AonwSpacing.xs +
      height(_progress(copy, option), theme.bodySmall, width) +
      AonwSpacing.xs +
      3 +
      (turnsRemaining == null
          ? 0
          : AonwSpacing.xs +
                height(
                  copy.recommendationTurns(turnsRemaining),
                  theme.bodySmall,
                  width,
                )) +
      (option.unlocks.isEmpty
          ? 0
          : AonwSpacing.sm +
                height(
                  _unlocks(copy, option),
                  theme.bodySmall,
                  width,
                  maxLines: 3,
                ));
}

double _textHeight(
  BuildContext context,
  String text,
  TextStyle? style,
  double width, {
  int? maxLines,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '…',
  )..layout(maxWidth: math.max(1, width));
  final result = painter.height;
  painter.dispose();
  return result;
}
