import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';

/// Both levels of the research inspector occupy the same inline frame.
final class ResearchDetailsLayer extends StatelessWidget {
  const ResearchDetailsLayer({
    required this.surfaceKey,
    required this.onClose,
    required this.builder,
    required this.priority,
    this.footerHeight = 0,
    this.scrollBeforeFocus = false,
    super.key,
  });

  final Key surfaceKey;
  final VoidCallback onClose;
  final LayoutWidgetBuilder builder;
  final MapGamepadPriority priority;
  final double footerHeight;
  final bool scrollBeforeFocus;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 620;
    return MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: priority,
      scrollBeforeFocus: scrollBeforeFocus,
      onCancel: onClose,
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
                    maxHeight: compact ? 560 + footerHeight : 640,
                  ),
                  child: AonwModalSurface(
                    footerHeight: footerHeight,
                    key: surfaceKey,
                    child: LayoutBuilder(builder: builder),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
