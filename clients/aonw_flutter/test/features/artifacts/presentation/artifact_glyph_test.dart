import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_copy.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_icon.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

void main() {
  testWidgets('all eight authored artifact symbols', (tester) async {
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    tester.view.physicalSize = const Size(800, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(
        theme: AonwTheme.dark,
        home: RepaintBoundary(
          key: const ValueKey('artifact-symbols'),
          child: Scaffold(
            body: Builder(
              builder: (context) => Wrap(
                children: [
                  for (final kind in WorldArtifactKindView.values)
                    SizedBox(
                      width: 200,
                      height: 160,
                      child: Column(
                        children: [
                          ArtifactIcon(kind: kind, size: 112),
                          Text(
                            ArtifactCopy.of(context).artifactName(kind),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('artifact-symbols')),
      matchesGoldenFile('goldens/artifact_symbols.png'),
    );
  });
}
