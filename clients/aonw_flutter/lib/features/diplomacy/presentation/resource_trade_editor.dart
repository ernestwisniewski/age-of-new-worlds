import 'package:flutter/material.dart';

import '../../../design_system/aonw_dialog_field.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../application/diplomacy_state.dart';
import '../application/resource_trade_offers_state.dart';
import '../read_model/diplomacy_view.dart';
import '../read_model/resource_trade_offers_view.dart';
import 'diplomacy_copy.dart';

final class ResourceTradeEditor extends StatefulWidget {
  const ResourceTradeEditor({
    required this.counterpartPlayerId,
    required this.state,
    required this.exchange,
    required this.enabled,
    required this.onAction,
    required this.onRetry,
    this.initialPurchase,
    super.key,
  });
  final String? counterpartPlayerId;
  final MapResource? initialPurchase;
  final ResourceTradeOffersState? state;
  final bool exchange;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final ValueChanged<String>? onRetry;

  @override
  State<ResourceTradeEditor> createState() => _ResourceTradeEditorState();
}

final class _ResourceTradeEditorState extends State<ResourceTradeEditor> {
  final _amount = TextEditingController(text: '1');
  final _duration = TextEditingController(text: '5');
  MapResource? _purchase;
  (MapResource, MapResource)? _exchange;
  var _invalid = false;

  ResourceTradeOffersView? get _offers {
    final state = widget.state;
    return state?.counterpartPlayerId == widget.counterpartPlayerId &&
            state?.view?.counterpartPlayerId == widget.counterpartPlayerId &&
            state?.loading == false &&
            state?.failure == null
        ? state?.view
        : null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    final state = widget.state;
    final offers = _offers;
    if (widget.counterpartPlayerId == null) return const SizedBox.shrink();
    if (state?.counterpartPlayerId != widget.counterpartPlayerId ||
        state == null ||
        state.loading) {
      return Text(l10n.resourceTradeOfferText('loading'));
    }
    if (state.failure case final failure?) {
      return _failure(copy, state, failure);
    }
    return _availableOffers(copy, offers);
  }

  Widget _availableOffers(DiplomacyCopy copy, ResourceTradeOffersView? offers) {
    final l10n = context.aonwL10n;
    if (offers == null) return const SizedBox.shrink();
    if (offers.blockedByWar) return Text(l10n.resourceTradeOfferText('war'));
    if (!widget.exchange &&
        offers.purchases.isEmpty &&
        widget.initialPurchase != null) {
      return _unavailable(copy);
    }
    if (widget.exchange ? offers.exchanges.isEmpty : offers.purchases.isEmpty) {
      return Text(
        l10n.resourceTradeOfferText(
          widget.exchange ? 'noExchanges' : 'noPurchases',
        ),
      );
    }
    return _form(copy, offers);
  }

  Widget _failure(
    DiplomacyCopy copy,
    ResourceTradeOffersState state,
    DiplomacyFailureView failure,
  ) {
    final l10n = context.aonwL10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.sm,
      children: [
        Text(copy.failure(failure)),
        TextButton(
          onPressed: widget.onRetry == null
              ? null
              : () => widget.onRetry!(state.counterpartPlayerId),
          child: Text(l10n.resourceTradeOfferText('retry')),
        ),
      ],
    );
  }

  Widget _unavailable(DiplomacyCopy copy) => Text(
    context.aonwL10n.resourceTradeUnavailable(
      copy.name(widget.initialPurchase!),
    ),
    key: const ValueKey('trade-purchase-unavailable'),
    style: AonwTextStyles.bodyStrong.copyWith(color: AonwColorTokens.warning),
  );

  Widget _form(DiplomacyCopy copy, ResourceTradeOffersView offers) {
    final missing = !widget.exchange && _selectedPurchase(offers) == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.md,
      children: [
        if (widget.exchange) ...[
          _exchangeField(copy, offers),
          _numberField(copy.duration, _duration, 'diplomacy-duration'),
        ] else ...[
          if (missing && widget.initialPurchase != null && _purchase == null)
            _unavailable(copy),
          _purchaseField(copy, offers),
          _purchaseTerms(copy),
          _paymentPreview(offers.maximumGoldPerTurn!),
        ],
        if (_invalid)
          Text(
            copy.invalid,
            key: const ValueKey('diplomacy-form-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            key: const ValueKey('submit-diplomacy-action'),
            onPressed: widget.enabled && !missing
                ? () => _submit(offers)
                : null,
            child: Text(copy.send),
          ),
        ),
      ],
    );
  }

  Widget _purchaseTerms(DiplomacyCopy copy) => LayoutBuilder(
    builder: (context, bounds) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final width = bounds.maxWidth;
      final fieldWidth = width / scale >= 320
          ? (width - AonwSpacing.md) / 2
          : width;
      return Wrap(
        spacing: AonwSpacing.md,
        runSpacing: AonwSpacing.md,
        children: [
          SizedBox(
            width: fieldWidth,
            child: _numberField(copy.goldPerTurn, _amount, 'diplomacy-amount'),
          ),
          SizedBox(
            width: fieldWidth,
            child: _numberField(copy.duration, _duration, 'diplomacy-duration'),
          ),
        ],
      );
    },
  );

  Widget _paymentPreview(int limit) => ValueListenableBuilder(
    valueListenable: _amount,
    builder: (context, value, _) {
      final text = context.aonwL10n;
      final amount = int.tryParse(value.text);
      final exceedsLimit = amount != null && amount > limit;
      return Wrap(
        key: const ValueKey('trade-payment-preview'),
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AonwSpacing.md,
        runSpacing: AonwSpacing.xs,
        children: [
          if (amount != null && amount >= 0)
            Text(
              text.resourceInventoryTradeGold(-amount),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: exceedsLimit
                    ? AonwColorTokens.warning
                    : AonwColorTokens.brandLight,
              ),
            ),
          Text(
            text.resourceTradeGoldLimit(limit),
            style: exceedsLimit
                ? AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.warning,
                  )
                : AonwTextStyles.bodySmall,
          ),
        ],
      );
    },
  );

  // Display and dispatch must resolve the same choice. A missing requested
  // resource requires an explicit new choice, including after a refresh.
  MapResource? _selectedPurchase(ResourceTradeOffersView offers) {
    final selected =
        _purchase ?? widget.initialPurchase ?? offers.purchases.firstOrNull;
    return offers.purchases.contains(selected) ? selected : null;
  }

  Widget _purchaseField(DiplomacyCopy copy, ResourceTradeOffersView offers) {
    final value = _selectedPurchase(offers);
    return DropdownButtonFormField<MapResource>(
      key: ValueKey(('trade-purchase', value)),
      initialValue: value,
      isExpanded: true,
      itemHeight: null,
      decoration: aonwDialogField(copy.resource),
      items: [
        for (final resource in offers.purchases)
          DropdownMenuItem(value: resource, child: Text(copy.name(resource))),
      ],
      onChanged: widget.enabled
          ? (value) => setState(() => _purchase = value)
          : null,
    );
  }

  Widget _exchangeField(DiplomacyCopy copy, ResourceTradeOffersView offers) {
    final pairs = [
      for (final pair in offers.exchanges)
        (pair.offeredResource, pair.requestedResource),
    ];
    final selected = _exchange ?? pairs.first;
    final value = pairs.contains(selected) ? selected : null;
    return DropdownButtonFormField<(MapResource, MapResource)>(
      key: ValueKey(('trade-exchange', value)),
      initialValue: value,
      isExpanded: true,
      itemHeight: null,
      decoration: aonwDialogField(
        context.aonwL10n.resourceTradeOfferText('exchange'),
      ),
      items: [
        for (final pair in pairs)
          DropdownMenuItem(
            value: pair,
            child: Text(
              context.aonwL10n.resourceTradeExchangePair(
                copy.name(pair.$1),
                copy.name(pair.$2),
              ),
            ),
          ),
      ],
      onChanged: widget.enabled
          ? (value) => setState(() => _exchange = value)
          : null,
    );
  }

  Widget _numberField(
    String label,
    TextEditingController controller,
    String key,
  ) => TextField(
    key: ValueKey(key),
    controller: controller,
    enabled: widget.enabled,
    onChanged: (_) {
      if (_invalid) setState(() => _invalid = false);
    },
    decoration: aonwDialogField(label),
    keyboardType: TextInputType.number,
  );

  void _submit(ResourceTradeOffersView offers) {
    if (!mounted || !widget.enabled || !identical(offers, _offers)) return;
    final duration = int.tryParse(_duration.text);
    final action = duration == null || duration <= 0
        ? null
        : widget.exchange
        ? _exchangeAction(offers, duration)
        : _purchaseAction(offers, duration);
    setState(() => _invalid = action == null);
    if (action != null) widget.onAction(action);
  }

  DiplomacyActionView? _purchaseAction(
    ResourceTradeOffersView offers,
    int duration,
  ) {
    final resource = _selectedPurchase(offers);
    final amount = int.tryParse(_amount.text);
    if (resource == null ||
        amount == null ||
        amount < 0 ||
        amount > offers.maximumGoldPerTurn!) {
      return null;
    }
    return OpenResourceTradeActionView(
      targetPlayerId: offers.counterpartPlayerId,
      resource: resource,
      goldPerTurn: amount,
      durationTurns: duration,
    );
  }

  DiplomacyActionView? _exchangeAction(
    ResourceTradeOffersView offers,
    int duration,
  ) {
    final pair =
        _exchange ??
        (
          offers.exchanges.first.offeredResource,
          offers.exchanges.first.requestedResource,
        );
    if (!offers.exchanges.any(
      (value) => (value.offeredResource, value.requestedResource) == pair,
    )) {
      return null;
    }
    return OpenResourceExchangeActionView(
      targetPlayerId: offers.counterpartPlayerId,
      offeredResource: pair.$1,
      requestedResource: pair.$2,
      durationTurns: duration,
    );
  }
}
