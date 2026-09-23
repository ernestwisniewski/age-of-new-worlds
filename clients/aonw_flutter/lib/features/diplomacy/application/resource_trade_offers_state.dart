import '../read_model/resource_trade_offers_view.dart';
import 'diplomacy_state.dart';

final class ResourceTradeOffersState {
  const ResourceTradeOffersState({
    required this.counterpartPlayerId,
    this.view,
    this.loading = false,
    this.failure,
  });
  final String counterpartPlayerId;
  final ResourceTradeOffersView? view;
  final bool loading;
  final DiplomacyFailureView? failure;
}
