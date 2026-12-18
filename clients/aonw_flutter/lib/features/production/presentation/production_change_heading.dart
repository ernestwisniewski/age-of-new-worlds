part of 'production_change_dialog.dart';

/// The archived header fits a single Cinzel line and a short gold rule.
/// Let long labels and accessibility text use the full row instead.
final class _ProductionChangeHeading extends StatelessWidget {
  const _ProductionChangeHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    const gold = AonwColorTokens.brand;
    const light = AonwColorTokens.brandLight;
    const background = AonwColorTokens.background;
    final contrast = MediaQuery.highContrastOf(context);
    final style = TextStyle(
      fontFamily: AonwTypography.headingFamily,
      fontSize: 15.5,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.05,
      color: contrast ? light : Color.lerp(gold, light, .35),
      fontFeatures: AonwTypography.tabularFigures,
      shadows: contrast
          ? null
          : [
              Shadow(
                color: background.withAlpha(235),
                offset: const Offset(0, 1),
              ),
              Shadow(
                color: background.withAlpha(210),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
              Shadow(color: gold.withAlpha(120), blurRadius: 18),
            ],
    );
    final text = Text(title, style: style);
    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (contrast ||
              MediaQuery.textScalerOf(context).scale(240) > bounds.maxWidth) {
            return text;
          }
          return Row(
            children: [
              Flexible(flex: 4, child: text),
              const SizedBox(width: 7),
              Flexible(flex: 2, child: _rule()),
            ],
          );
        },
      ),
    );
  }

  Widget _rule() {
    const color = AonwColorTokens.brand;
    return Row(
      children: [
        Transform.rotate(
          angle: .7853981634,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AonwColorTokens.brandLight.withAlpha(190),
              boxShadow: [BoxShadow(color: color.withAlpha(85), blurRadius: 8)],
            ),
            child: const SizedBox.square(dimension: 4),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withAlpha(150), color.withAlpha(0)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AonwColorTokens.background.withAlpha(190),
                  blurRadius: 5,
                ),
              ],
            ),
            child: const SizedBox(height: 1.2),
          ),
        ),
      ],
    );
  }
}
