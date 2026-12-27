import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';

/// Selection and turn controls share one measured layout above the safe area.
/// The command stays outside the selection's scrollable content.
final class MapBottomDock extends StatelessWidget {
  const MapBottomDock({this.selection, this.command, super.key});

  final Widget? selection;
  final Widget? command;

  @override
  Widget build(BuildContext context) {
    if (selection == null && command == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) =>
          _safeDock(context, constraints.biggest),
    );
  }

  Widget _safeDock(BuildContext context, Size size) {
    final short = size.height < 520 && size.width > size.height;
    final horizontal = AonwHudFrame.reservesMenu(context)
        ? AonwMapStyle.inset
        : size.width >= 900
        ? 16.0
        : 10.0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          short ? 64 : horizontal,
          0,
          short ? 8 : horizontal,
          short
              ? 6
              : AonwHudFrame.reservesMenu(context)
              ? AonwMapStyle.inset
              : 10,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _layout(context, constraints, short, size.width),
        ),
      ),
    );
  }

  Widget _layout(
    BuildContext context,
    BoxConstraints constraints,
    bool short,
    double width,
  ) {
    final inline = _inlineCommand(context, short);
    final card =
        selection != null &&
        !short &&
        constraints.maxHeight >= 530 &&
        AonwHudFrame.reservesMenu(context);
    final hasFooter = card && command != null;
    return MapBottomDockLayout(
      card: card,
      hasFooter: hasFooter,
      shortLandscape: short,
      compactCommand: inline ? command : null,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          key: const ValueKey('map-bottom-dock'),
          constraints: BoxConstraints(
            maxWidth: card
                ? MapBottomDockLayout.cardMaxWidth
                : short
                ? (width - 120).clamp(360, 760)
                : 840,
            maxHeight: _height(
              context,
              constraints.maxHeight,
              short,
              hasFooter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _sections(context, inline, card),
          ),
        ),
      ),
    );
  }

  bool _inlineCommand(BuildContext context, bool short) =>
      short &&
      selection != null &&
      MediaQuery.textScalerOf(context).scale(13) <= 19.5;

  List<Widget> _sections(BuildContext context, bool inline, bool card) => [
    if (selection case final content?) Flexible(child: content),
    if (!inline && !card && selection != null && command != null)
      const SizedBox(height: AonwSpacing.sm),
    if (!inline && command != null)
      if (card)
        DecoratedBox(
          decoration: MapBottomDockLayout.cardDecoration(context, footer: true),
          child: Padding(
            padding: MapBottomDockLayout.footerPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1, color: AonwMapStyle.line),
                const SizedBox(height: 4),
                command!,
              ],
            ),
          ),
        )
      else
        command!,
  ];

  double _height(
    BuildContext context,
    double available,
    bool short,
    bool hasFooter,
  ) {
    final reserve = short ? 128.0 : 160.0;
    final limit = math.max(0.0, available - reserve);
    final largeText = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    final normal = largeText && selection != null
        ? limit
        : math.min(available * (short ? 0.7 : 0.52), limit);
    if (!hasFooter) return normal;
    // At small heights, a card with a pinned footer must also accommodate
    // stacked inspection shortcuts, two rows of orders and the first move tip.
    // Cards require at least 530 logical pixels, leaving 120 for the map.
    return math.max(normal, 410.0);
  }
}

/// Shares the actual map viewport policy with the selection surface.
final class MapBottomDockLayout extends InheritedWidget {
  const MapBottomDockLayout({
    required this.shortLandscape,
    this.compactCommand,
    this.card = false,
    this.hasFooter = false,
    required super.child,
    super.key,
  });

  static const cardMaxWidth = 440.0;
  static const _inset = 10.0;
  static const cardPadding = EdgeInsets.symmetric(
    horizontal: _inset,
    vertical: 4,
  );
  static const footerPadding = EdgeInsets.fromLTRB(_inset, 0, _inset, 4);

  final bool shortLandscape;
  final Widget? compactCommand;
  final bool card;
  final bool hasFooter;

  static MapBottomDockLayout? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MapBottomDockLayout>();

  static BoxDecoration cardDecoration(
    BuildContext context, {
    bool footer = false,
    bool joined = false,
  }) {
    const radius = Radius.circular(12);
    final edge = AonwMapStyle.hudEdge(context);
    return BoxDecoration(
      color: AonwMapStyle.hudSurface(context),
      borderRadius: BorderRadius.vertical(
        top: footer ? Radius.zero : radius,
        bottom: joined ? Radius.zero : radius,
      ),
      border: Border(
        left: edge,
        right: edge,
        top: footer ? BorderSide.none : edge,
        bottom: joined ? BorderSide.none : edge,
      ),
    );
  }

  static Widget? commandOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MapBottomDockLayout>()
      ?.compactCommand;

  static bool isShortLandscape(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MapBottomDockLayout>()
          ?.shortLandscape ??
      false;

  @override
  bool updateShouldNotify(MapBottomDockLayout oldWidget) =>
      card != oldWidget.card ||
      hasFooter != oldWidget.hasFooter ||
      shortLandscape != oldWidget.shortLandscape ||
      compactCommand != oldWidget.compactCommand;
}
