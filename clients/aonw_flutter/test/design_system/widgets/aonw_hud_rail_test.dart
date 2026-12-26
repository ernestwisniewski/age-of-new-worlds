import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('one narrow rail keeps targets and badges tappable', (
    tester,
  ) async {
    var taps = 0;
    var holds = 0;
    await tester.pumpWidget(_app(onTap: () => taps++, onHold: () => holds++));
    final button = find.byType(AonwHudIconButton);
    final rail = find.byKey(const ValueKey('map-side-rail'));
    expect(tester.getRect(rail), const Rect.fromLTWH(12, 76, 48, 240));
    expect(tester.getSize(button), const Size.square(48));
    expect(tester.getCenter(rail).dx, tester.getCenter(button).dx);
    expect(tester.getTopLeft(button), tester.getTopLeft(rail));
    expect(_badgeSurface(tester).color, Colors.transparent);
    expect(
      tester.widget<AonwToolbarIcon>(find.byType(AonwToolbarIcon)).size,
      21,
    );
    await tester.tapAt(tester.getCenter(find.text('2')));
    await tester.longPress(button);
    expect((taps, holds), (1, 1));
  });

  testWidgets('selected actions retain keyboard and high-contrast cues', (
    tester,
  ) async {
    await tester.pumpWidget(_app(active: true, highContrast: true));
    final material = _badgeSurface(tester);
    expect(material.color, AonwMapStyle.subtle);
    expect(
      (material.shape! as RoundedRectangleBorder).side,
      const BorderSide(color: AonwMapStyle.gold, width: 2),
    );
    final glyph = tester.widget<AonwToolbarIcon>(find.byType(AonwToolbarIcon));
    expect(glyph.color, AonwColorTokens.brandLight);
    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.isSelected, isTrue);
    expect(
      button.style!.side!.resolve({WidgetState.focused}),
      const BorderSide(color: AonwColorTokens.textBright, width: 2),
    );
  });

  testWidgets('embedded buttons keep the standard presentation', (
    tester,
  ) async {
    await tester.pumpWidget(_app(hasMenu: false));
    expect(
      tester.getSize(find.byType(AonwHudIconButton)),
      const Size.square(48),
    );
    expect(find.byKey(const ValueKey('map-side-rail')), findsNothing);
    expect(find.byType(AonwToolbarIcon), findsNothing);
  });

  testWidgets('hidden rail leaves no focused or tappable button', (
    tester,
  ) async {
    await tester.pumpWidget(_app(hidden: true));
    expect(find.byKey(const ValueKey('map-side-rail')), findsNothing);
    expect(find.byType(IconButton), findsNothing);
    expect(find.text('2'), findsNothing);
  });

  testWidgets('short screens use one row with no trailing guide slot', (
    tester,
  ) async {
    await tester.pumpWidget(_app(size: const Size(667, 375), hints: false));
    final rail = find.byKey(const ValueKey('map-side-rail'));
    expect(tester.getRect(rail), const Rect.fromLTWH(12, 76, 192, 48));
  });
}

Material _badgeSurface(WidgetTester tester) => tester.widget<Material>(
  find.ancestor(of: find.text('2'), matching: find.byType(Material)).first,
);

Widget _app({
  VoidCallback? onTap,
  VoidCallback? onHold,
  bool active = false,
  bool highContrast = false,
  bool hasMenu = true,
  bool hidden = false,
  bool hints = true,
  Size size = const Size(390, 844),
}) => MaterialApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(size: size, highContrast: highContrast),
      child: AonwHudFrame(
        hasMenu: hasMenu,
        hasGuide: true,
        hideSideActions: hidden,
        child: Builder(
          builder: (context) => Stack(
            children: [
              AonwHudSideRail(includeHints: hints),
              Positioned(
                top: AonwHudSideMenuLayout.top(context),
                left: AonwHudSideMenuLayout.left(context),
                child: AonwHudIconButton(
                  tooltip: 'Help',
                  icon: const Icon(Icons.help_outline),
                  mapIcon: AonwToolbarIconData.help,
                  badgeLabel: '2',
                  active: active,
                  onPressed: onTap ?? () {},
                  onLongPress: onHold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
