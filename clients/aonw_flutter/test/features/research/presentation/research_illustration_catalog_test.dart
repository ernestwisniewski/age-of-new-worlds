import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/research/presentation/research_unlock_details.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/l10n/generated/aonw_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'every technology has a decoded illustration and six descriptions',
    () async {
      final scope = SpriteFrames.createScope();
      addTearDown(scope.dispose);
      for (final technology in TechnologyIdView.values) {
        final frame = await scope.load(
          SpriteFrameId('technology.${technology.name}'),
        );
        expect(frame.source.isEmpty, isFalse);
        for (final locale in AonwLocalizations.supportedLocales) {
          final l10n = lookupAonwLocalizations(locale);
          expect(
            l10n.technologyDescription(technology.name),
            isNotEmpty,
            reason: '$locale ${technology.name}',
          );
        }
      }
      expect(SpriteFrames.debugAtlasBytes.keys, ['technologies']);
    },
  );
  test('every unlock kind resolves an existing decoded illustration', () async {
    final scope = SpriteFrames.createScope();
    addTearDown(scope.dispose);
    for (final unlock in const [
      TechnologyUnlockView(
        kind: TechnologyUnlockKindView.building,
        target: 'granary',
      ),
      TechnologyUnlockView(
        kind: TechnologyUnlockKindView.unit,
        target: 'warrior',
      ),
      TechnologyUnlockView(
        kind: TechnologyUnlockKindView.wonder,
        target: 'greatLibrary',
      ),
      TechnologyUnlockView(
        kind: TechnologyUnlockKindView.improvement,
        target: 'farm',
      ),
      TechnologyUnlockView(
        kind: TechnologyUnlockKindView.resourceVisibility,
        target: 'iron',
      ),
    ]) {
      final frame = await scope.load(researchUnlockArtwork(unlock));
      expect(
        frame.source.isEmpty,
        isFalse,
        reason: '${unlock.kind} ${unlock.target}',
      );
    }
  });
}
