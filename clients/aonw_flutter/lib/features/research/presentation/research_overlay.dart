import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../onboarding/presentation/first_turn_guide_targets.dart';
import '../application/research_state.dart';
import '../read_model/research_view.dart';
import 'research_browser.dart';
import 'research_copy.dart';
import 'research_navigation.dart';
import 'research_unlock_inspector.dart';
import 'research_unlock_list.dart';
import 'technology_card_content.dart';

part 'research_catalog.dart';
part 'research_panel.dart';
part 'research_recommendations.dart';
part 'technology_option_card.dart';

final class ResearchOverlay extends StatelessWidget {
  const ResearchOverlay({
    required this.state,
    required this.selectionRequired,
    required this.open,
    required this.onOpenChanged,
    required this.onSelect,
    required this.onRetry,
    this.trailingReserve = 0,
    this.readOnly = false,
    super.key,
  });

  final bool readOnly;
  final ResearchState state;
  final bool selectionRequired;
  final bool open;
  final ValueChanged<bool>? onOpenChanged;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onRetry;
  final double trailingReserve;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = ResearchCopy.of(context);
      return Stack(
        children: [
          _trigger(context, copy, open),
          if (open)
            Positioned(
              top: AonwHudSideMenuLayout.top(context),
              left: _panelMargin(constraints.maxWidth - trailingReserve),
              right:
                  _panelMargin(constraints.maxWidth - trailingReserve) +
                  trailingReserve,
              bottom: AonwSpacing.md,
              child: MapGamepadRegion(
                section: MapHudSection.globalActions,
                priority: MapGamepadPriority.panel,
                onCancel: onOpenChanged == null
                    ? null
                    : () => onOpenChanged?.call(false),
                child: SafeArea(
                  child: AonwPanel(
                    ornamented: true,
                    semanticLabel: copy.text(ResearchText.title),
                    liveRegion: selectionRequired,
                    maxWidth: 980,
                    padding: const EdgeInsets.all(AonwSpacing.md),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _header(context, copy),
                          if (selectionRequired)
                            Text(
                              copy.text(ResearchText.selectionRequired),
                              key: const ValueKey(
                                'research-selection-required',
                              ),
                            ),
                          Expanded(
                            child: ResearchPanel(
                              readOnly: readOnly,
                              state: state,
                              onSelect: onSelect,
                              onRetry: onRetry,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _header(BuildContext context, ResearchCopy copy) => Row(
    children: [
      Expanded(
        child: Text(
          copy.text(ResearchText.title),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      AonwIconButton(
        key: const ValueKey('close-research'),
        tooltip: copy.text(ResearchText.close),
        onPressed: onOpenChanged == null ? null : () => onOpenChanged!(false),
        icon: Icons.close,
      ),
    ],
  );

  Widget _trigger(
    BuildContext context,
    ResearchCopy copy,
    bool open,
  ) => Positioned(
    top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.research),
    left: AonwHudSideMenuLayout.actionLeft(context, AonwHudSideAction.research),
    child: FirstTurnGuideTarget(
      anchor: FirstTurnGuideAnchor.research,
      child: AonwHudIconButton(
        key: const ValueKey('open-research'),
        tooltip: copy.text(ResearchText.open),
        onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
        active: open,
        icon: const Icon(Icons.science),
      ),
    ),
  );
}

final class _ResearchSummary extends StatelessWidget {
  const _ResearchSummary({required this.options});

  final ResearchOptionsView options;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final active = options.activeTechnology;
    final turns = options.options
        .where((option) => option.technology == active)
        .firstOrNull
        ?.turnsRemaining;
    return Wrap(
      spacing: AonwSpacing.md,
      runSpacing: AonwSpacing.xs,
      children: [
        Text(
          '${copy.text(ResearchText.sciencePerTurn)}: '
          '${options.scienceYield.total}',
        ),
        Text('${copy.text(ResearchText.overflow)}: ${options.scienceOverflow}'),
        Text(
          '${copy.text(ResearchText.active)}: '
          '${active == null ? copy.text(ResearchText.none) : copy.technology(active)}'
          '${turns == null ? '' : ' · ${copy.recommendationTurns(turns)}'}',
        ),
      ],
    );
  }
}

double _panelMargin(double width) => math.max(12, (width - 980) / 2);
