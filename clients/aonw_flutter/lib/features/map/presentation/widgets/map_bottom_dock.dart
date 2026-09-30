import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';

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
    final horizontal = size.width >= 900 ? 16.0 : 10.0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          short ? 64 : horizontal,
          0,
          short ? 8 : horizontal,
          short ? 6 : 10,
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
    return MapBottomDockLayout(
      shortLandscape: short,
      compactCommand: inline ? command : null,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          key: const ValueKey('map-bottom-dock'),
          constraints: BoxConstraints(
            maxWidth: short ? (width - 120).clamp(360, 760) : 840,
            maxHeight: _height(context, constraints.maxHeight, short),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _sections(inline),
          ),
        ),
      ),
    );
  }

  bool _inlineCommand(BuildContext context, bool short) =>
      short &&
      selection != null &&
      MediaQuery.textScalerOf(context).scale(13) <= 19.5;

  List<Widget> _sections(bool inline) => [
    if (selection case final content?) Flexible(child: content),
    if (!inline && selection != null && command != null)
      const SizedBox(height: AonwSpacing.sm),
    if (!inline) ?command,
  ];

  double _height(BuildContext context, double available, bool short) {
    final reserve = short ? 128.0 : 160.0;
    final largeText = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    return math.max(
      0,
      largeText && selection != null
          ? available - reserve
          : math.min(available * (short ? 0.7 : 0.52), available - reserve),
    );
  }
}

/// Shares the actual map viewport policy with the selection surface.
final class MapBottomDockLayout extends InheritedWidget {
  const MapBottomDockLayout({
    required this.shortLandscape,
    this.compactCommand,
    required super.child,
    super.key,
  });

  final bool shortLandscape;
  final Widget? compactCommand;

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
      shortLandscape != oldWidget.shortLandscape ||
      compactCommand != oldWidget.compactCommand;
}
