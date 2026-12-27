import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_details_header.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_unlock_details.dart';
import 'research_unlock_inspector.dart';
import 'technology_details_layer.dart';

part 'technology_details_progress.dart';
part 'technology_details_unlocks.dart';

const _accent = AonwColorTokens.scienceAccent;
const _actionInsets = EdgeInsets.fromLTRB(16, 4, 16, 13);
final _actionHeight = AonwSizes.minimumInteractive + _actionInsets.vertical;

/// The original inline inspection layer. Keep the underlying browser mounted
/// so closing a detail never resets the graph, its path, or list positions.
final class TechnologyDetails extends StatelessWidget {
  const TechnologyDetails({
    required this.option,
    required this.enabled,
    required this.fromTree,
    required this.onSelect,
    required this.onClose,
    this.returnButton,
    super.key,
  });

  final ResearchOptionView option;
  final bool enabled;
  final bool fromTree;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onClose;
  final Widget? returnButton;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Offstage(
      offstage: ResearchUnlockScope.of(context).inspectingDetails,
      child: ResearchDetailsLayer(
        surfaceKey: ValueKey((
          fromTree ? 'research-option' : 'research-detail',
          option.technology.name,
        )),
        priority: MapGamepadPriority.popup,
        onClose: onClose,
        footerHeight: _actionHeight,
        builder: (context, bounds) => _panel(context, bounds, copy),
      ),
    );
  }

  Widget _panel(
    BuildContext context,
    BoxConstraints bounds,
    ResearchCopy copy,
  ) {
    final captionWidth =
        bounds.maxWidth -
        (returnButton == null ? 0 : AonwSizes.minimumInteractive);
    final header = AonwDetailsHeader(
      leading: returnButton,
      title: copy.technology(option.technology),
      subtitle: copy.era(option.era),
      accent: _accent,
      artworkAlpha: 38,
      artwork: AonwSpriteThumbnail(
        frame: SpriteFrameId('technology.${option.technology.name}'),
        size: 50,
        fit: BoxFit.contain,
        raised: true,
      ),
      closeKey: const ValueKey('close-technology-details'),
      onClose: onClose,
      stacked:
          captionWidth < 261 || MediaQuery.textScalerOf(context).scale(10) > 15,
    );
    final action = _selection(copy);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final scrollAll =
        bounds.maxHeight < 240 * scale || captionWidth < 260 * scale;
    final scroll = SingleChildScrollView(
      key: PageStorageKey(('research-tree-details', option.technology)),
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (scrollAll) header,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: _body(copy),
          ),
          if (scrollAll) action,
        ],
      ),
    );
    if (scrollAll) return scroll;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Flexible(child: scroll),
        action,
      ],
    );
  }

  Widget _body(ResearchCopy copy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          copy.description(option.technology),
          style: AonwTextStyles.body.copyWith(
            color: AonwColorTokens.textPrimary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),
        _TechnologyProgress(option: option),
        const SizedBox(height: 16),
        _section(copy.requirements),
        _line(copy.requirementsLabel(option)),
        if (copy.blockedLabel(option) case final blocked?) _line(blocked),
        const SizedBox(height: 13),
        _section(copy.unlocks),
        _DetailUnlocks(option: option),
        const SizedBox(height: 13),
        _section(copy.effects),
        for (final line in copy.effectLines(option)) _line(line),
        const SizedBox(height: 13),
        _section(copy.boosts),
        for (final line in copy.boostLines(option)) _line(line),
        const SizedBox(height: 13),
      ],
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      title.toUpperCase(),
      style: AonwTextStyles.toolbarLabel.copyWith(color: _accent),
    ),
  );

  Widget _line(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      '• $text',
      style: AonwTextStyles.bodySmall.copyWith(
        height: 1.25,
        color: AonwColorTokens.textPrimary,
      ),
    ),
  );

  Widget _selection(ResearchCopy copy) {
    final available =
        option.availability == TechnologyAvailabilityView.available;
    return Padding(
      padding: _actionInsets,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: AonwButton(
          key: ValueKey((
            fromTree ? 'select-technology' : 'select-detail',
            option.technology.name,
          )),
          onPressed: enabled && available
              ? () => onSelect(option.technology)
              : null,
          label: copy.text(ResearchText.choose),
          disabledReason: available
              ? null
              : copy.availability(option.availability),
        ),
      ),
    );
  }
}
