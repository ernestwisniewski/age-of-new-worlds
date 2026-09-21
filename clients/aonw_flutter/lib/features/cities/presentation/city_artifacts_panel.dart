import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../artifacts/presentation/artifact_copy.dart';
import '../../artifacts/presentation/artifact_icon.dart';
import '../../artifacts/read_model/artifact_view.dart';
import '../read_model/city_economy_view.dart';
import 'city_economy_copy.dart';
import 'city_economy_widgets.dart';
import 'city_inspection_panel.dart';

final class CityArtifactsPanel extends StatelessWidget {
  const CityArtifactsPanel({
    required this.cityName,
    required this.artifacts,
    required this.economy,
    required this.onClose,
    super.key,
  });

  final String cityName;
  final List<WorldArtifactView> artifacts;
  final CityEconomyView economy;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = ArtifactCopy.of(context);
    return CityInspectionPanel(
      title: '${context.aonwL10n.cityStoredArtifacts} · $cityName',
      onClose: onClose,
      closeKey: const ValueKey('close-city-artifacts'),
      slivers: [
        SliverList.list(
          children: [
            for (final artifact in artifacts)
              Padding(
                key: ValueKey(('stored-artifact', artifact.id)),
                padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                child: Row(
                  children: [
                    ArtifactIcon(kind: artifact.kind),
                    const SizedBox(width: AonwSpacing.sm),
                    Expanded(
                      child: Text(
                        copy.artifactName(artifact.kind),
                        style: AonwTextStyles.cardTitle,
                      ),
                    ),
                  ],
                ),
              ),
            _CityContribution(economy: economy),
          ],
        ),
      ],
    );
  }
}

final class _CityContribution extends StatelessWidget {
  const _CityContribution({required this.economy});
  final CityEconomyView economy;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    return CityEconomySection(
      title: context.aonwL10n.cityArtifactContribution,
      children: [
        for (final source in economy.sources)
          if (source.kind == CityEconomySourceKindView.artifact)
            CityYieldValues(value: source.value, signed: true),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.science),
          value: copy.signed(economy.science.artifacts),
        ),
      ],
    );
  }
}
