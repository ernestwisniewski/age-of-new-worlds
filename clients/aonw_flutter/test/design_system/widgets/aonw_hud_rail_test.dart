import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'live rail centers the divider and draws its rim over the badge',
    (tester) async {
      var taps = 0;
      var holds = 0;
      await tester.pumpWidget(_app(onTap: () => taps++, onHold: () => holds++));
      final button = find.byType(AonwHudIconButton);
      final divider = find.byType(AonwHudSideMenuSeparator);
      expect(tester.getSize(button), const Size.square(44));
      expect(tester.getSize(divider), const Size(44, 10));
      expect(tester.getCenter(divider).dx, tester.getCenter(button).dx);
      expect(
        tester.getCenter(find.text('2')),
        tester.getTopRight(button) + const Offset(-6, 6),
      );
      final material = _badgeSurface(tester);
      final rim = material.shape! as RoundedRectangleBorder;
      expect(material.borderOnForeground, isTrue);
      expect(rim.borderRadius, BorderRadius.circular(10));
      expect(rim.side.color, AonwColorTokens.brand.withAlpha(92));
      await tester.tapAt(tester.getCenter(find.text('2')));
      await tester.longPress(button);
      expect((taps, holds), (1, 1));
    },
  );

  testWidgets('selected actions retain keyboard and high-contrast cues', (
    tester,
  ) async {
    await tester.pumpWidget(_app(active: true, highContrast: true));
    final material = _badgeSurface(tester);
    expect(material.color, AonwColorTokens.background);
    expect(
      (material.shape! as RoundedRectangleBorder).side,
      const BorderSide(color: AonwColorTokens.brand, width: 2),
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

  testWidgets('embedded buttons keep the larger target and standard divider', (
    tester,
  ) async {
    await tester.pumpWidget(_app(hasMenu: false));
    expect(
      tester.getSize(find.byType(AonwHudIconButton)),
      const Size.square(48),
    );
    expect(
      tester.getSize(find.byType(AonwHudSideMenuSeparator)),
      const Size(48, 10),
    );
    expect(find.byType(AonwToolbarIcon), findsNothing);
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
}) => MaterialApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        highContrast: highContrast,
      ),
      child: AonwHudFrame(
        hasMenu: hasMenu,
        hasGuide: true,
        child: Column(
          children: [
            AonwHudIconButton(
              tooltip: 'Help',
              icon: const Icon(Icons.help_outline),
              mapIcon: AonwToolbarIconData.help,
              badgeLabel: '2',
              active: active,
              onPressed: onTap ?? () {},
              onLongPress: onHold,
            ),
            const AonwHudSideMenuSeparator(),
          ],
        ),
      ),
    ),
  ),
);
