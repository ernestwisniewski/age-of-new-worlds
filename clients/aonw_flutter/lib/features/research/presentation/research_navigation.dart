import 'package:flutter/widgets.dart';

import '../read_model/research_view.dart';

/// Presentation state retained while a query reloads. No recipient data or
/// command availability is cached; those always come from the latest options.
final class ResearchNavigation {
  final storage = PageStorageBucket();
  bool tree = false;
  bool catalog = false;
  TechnologyIdView? selected;
  TechnologyIdView? pathTarget;

  void revalidate(List<ResearchOptionView> options) {
    if (!options.any((option) => option.technology == selected)) {
      selected = null;
    }
    if (!options.any((option) => option.technology == pathTarget)) {
      pathTarget = null;
    }
  }
}
