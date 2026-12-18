import 'package:flutter/widgets.dart';

import '../read_model/research_view.dart';

typedef ResearchUnlockLocation = ({
  TechnologyIdView technology,
  TechnologyUnlockKindView kind,
  String target,
  bool fromDetails,
});

/// Presentation state retained while a query reloads. No recipient data or
/// command availability is cached; those always come from the latest options.
final class ResearchNavigation {
  final storage = PageStorageBucket();
  bool tree = false;
  bool catalog = false;
  TechnologyIdView? selected;
  TechnologyIdView? pathTarget;
  ResearchUnlockLocation? inspectedUnlock;

  void revalidate(List<ResearchOptionView> options) {
    if (!options.any((option) => option.technology == selected)) {
      selected = null;
    }
    if (!options.any((option) => option.technology == pathTarget)) {
      pathTarget = null;
    }
    if (!options.any((option) => hasUnlock(option, inspectedUnlock))) {
      inspectedUnlock = null;
    }
  }
}

bool hasUnlock(ResearchOptionView option, ResearchUnlockLocation? location) =>
    location != null &&
    option.technology == location.technology &&
    option.unlocks.any(
      (unlock) =>
          unlock.kind == location.kind && unlock.target == location.target,
    );
