import '../read_model/diplomacy_history_view.dart';
import 'diplomacy_state.dart';

final class DiplomacyHistoryState {
  const DiplomacyHistoryState({
    required this.counterpartPlayerId,
    this.view,
    this.loading = false,
    this.failure,
  });
  final String counterpartPlayerId;
  final DiplomacyHistoryView? view;
  final bool loading;
  final DiplomacyFailureView? failure;
}
