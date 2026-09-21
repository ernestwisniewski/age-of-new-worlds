import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../read_model/city_economy_view.dart';
import 'city_economy_copy.dart';
import 'city_economy_growth.dart';
import 'city_economy_sources.dart';
import 'city_economy_widgets.dart';

/// Inspection stays in the selection tree so recipient changes remove its data.
final class CityEconomyPanel extends StatelessWidget {
  const CityEconomyPanel({
    required this.economy,
    required this.cityName,
    required this.onClose,
    this.coreCityName,
    super.key,
  });

  final CityEconomyView economy;
  final String cityName;
  final VoidCallback onClose;
  final String? coreCityName;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    return MapGamepadRegion(
      section: MapHudSection.selectionActions,
      priority: MapGamepadPriority.panel,
      scrollBeforeFocus: true,
      onCancel: onClose,
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * .4).clamp(0, 420),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${copy.text(CityEconomyText.title)} · $cityName',
                    style: AonwTextStyles.cardTitle,
                  ),
                ),
                IconButton(
                  key: const ValueKey('close-city-economy'),
                  onPressed: onClose,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AonwSpacing.sm),
            Expanded(child: _EconomyScroll(child: _details())),
          ],
        ),
      ),
    );
  }

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CityEconomySources(economy: economy),
      const SizedBox(height: AonwSpacing.sm),
      _GrowthAndScience(economy: economy),
      const SizedBox(height: AonwSpacing.sm),
      _Cohesion(economy: economy, coreCityName: coreCityName),
      if (economy.project case final project?) ...[
        const SizedBox(height: AonwSpacing.sm),
        _Project(project: project),
      ],
    ],
  );
}

final class _EconomyScroll extends StatefulWidget {
  const _EconomyScroll({required this.child});
  final Widget child;

  @override
  State<_EconomyScroll> createState() => _EconomyScrollState();
}

final class _EconomyScrollState extends State<_EconomyScroll> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: _controller,
      padding: const EdgeInsets.only(right: AonwSpacing.md),
      child: widget.child,
    ),
  );
}

final class _GrowthAndScience extends StatelessWidget {
  const _GrowthAndScience({required this.economy});
  final CityEconomyView economy;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final growth = CityEconomyGrowth(growth: economy.growth);
      final science = CityEconomyScience(science: economy.science);
      if (constraints.maxWidth < 660 ||
          MediaQuery.textScalerOf(context).scale(14) > 20) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            growth,
            const SizedBox(height: AonwSpacing.sm),
            science,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: growth),
          const SizedBox(width: AonwSpacing.sm),
          Expanded(child: science),
        ],
      );
    },
  );
}

final class _Cohesion extends StatelessWidget {
  const _Cohesion({required this.economy, required this.coreCityName});
  final CityEconomyView economy;
  final String? coreCityName;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final cohesion = economy.cohesion;
    return CityEconomySection(
      title: copy.text(CityEconomyText.cohesion),
      children: [
        CityEconomyMetric(
          label: copy.text(CityEconomyText.coreCity),
          value: coreCityName ?? cohesion.coreCityId,
        ),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.distance),
          value: copy.number(cohesion.distance),
        ),
        Text(
          copy.text(
            cohesion.connected
                ? CityEconomyText.connected
                : CityEconomyText.disconnected,
          ),
          style: AonwTextStyles.body,
        ),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.cohesionCost),
          value: copy.number(cohesion.cost),
          emphasized: true,
        ),
      ],
    );
  }
}

final class _Project extends StatelessWidget {
  const _Project({required this.project});
  final CityEconomyProjectView project;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    return CityEconomySection(
      title:
          '${copy.text(CityEconomyText.project)}: '
          '${copy.l10n.cityContentName(project.kind)}',
      children: [
        CityEconomyMetric(
          label: copy.text(CityEconomyText.projectProduction),
          value: copy.number(project.production),
        ),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.projectOutput),
          value: copy.number(project.output),
          emphasized: true,
        ),
      ],
    );
  }
}
