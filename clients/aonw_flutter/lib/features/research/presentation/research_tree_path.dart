import '../read_model/research_view.dart';

/// A visual projection of the supplied prerequisite graph. This never decides
/// whether research is available; the recipient's availability remains final.
final class ResearchTreePath {
  ResearchTreePath(List<ResearchOptionView> options, this.target) {
    final byId = {for (final option in options) option.technology: option};
    void visit(TechnologyIdView id) {
      final option = byId[id];
      if (option == null || !_members.add(id)) return;
      for (final prerequisite in option.prerequisites) {
        _edges.add((prerequisite, id));
        visit(prerequisite);
      }
    }

    if (target case final id?) visit(id);
  }

  final TechnologyIdView? target;
  final _members = <TechnologyIdView>{};
  final _edges = <(TechnologyIdView, TechnologyIdView)>{};

  bool contains(TechnologyIdView technology) => _members.contains(technology);

  bool connects(TechnologyIdView from, TechnologyIdView to) =>
      _edges.contains((from, to));
}
