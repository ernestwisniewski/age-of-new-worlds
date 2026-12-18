import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/research_view.dart';
import 'research_copy.dart';
import 'research_unlock_details.dart';
import 'research_unlock_inspector.dart';

part 'technology_details_header.dart';
part 'technology_details_progress.dart';
part 'technology_details_unlocks.dart';

const _accent = AonwColorTokens.scienceAccent;

/// The original inline inspection layer. Keep the underlying browser mounted
/// so closing a detail never resets the graph, its path, or list positions.
final class TechnologyDetails extends StatelessWidget {
  const TechnologyDetails({
    required this.option,
    required this.enabled,
    required this.fromTree,
    required this.onSelect,
    required this.onClose,
    super.key,
  });

  final ResearchOptionView option;
  final bool enabled;
  final bool fromTree;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 620;
    final copy = ResearchCopy.of(context);
    return MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: MapGamepadPriority.popup,
      onCancel: onClose,
      scrollBeforeFocus: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: Stack(
          fit: StackFit.expand,
          children: [
            ModalBarrier(
              color: AonwColorTokens.background.withAlpha(188),
              onDismiss: onClose,
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 8 : 14),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: compact ? double.infinity : 560,
                    maxHeight: compact ? 560 : 640,
                  ),
                  child: AonwModalSurface(
                    key: ValueKey((
                      fromTree ? 'research-option' : 'research-detail',
                      option.technology.name,
                    )),
                    child: LayoutBuilder(
                      builder: (context, bounds) =>
                          _panel(context, bounds, copy),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(
    BuildContext context,
    BoxConstraints bounds,
    ResearchCopy copy,
  ) {
    final header = _DetailsHeader(
      option: option,
      onClose: onClose,
      stacked:
          bounds.maxWidth < 261 ||
          MediaQuery.textScalerOf(context).scale(10) > 15,
    );
    final action = _selection(copy);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final scrollAll =
        bounds.maxHeight < 240 * scale || bounds.maxWidth < 260 * scale;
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
    final requirements = option.prerequisites.map(copy.technology).join(', ');
    final blocked = option.blockedBy.map(copy.technology).join(', ');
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
        _section(copy.text(ResearchText.prerequisites)),
        _line(
          requirements.isEmpty ? copy.text(ResearchText.none) : requirements,
        ),
        if (blocked.isNotEmpty)
          _line('${copy.text(ResearchText.blockedBy)}: $blocked'),
        const SizedBox(height: 13),
        _section(copy.text(ResearchText.unlocks)),
        _DetailUnlocks(option: option),
        const SizedBox(height: 13),
        _section(copy.text(ResearchText.boost)),
        _line(copy.discount(option.boostDiscountBasisPoints)),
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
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
