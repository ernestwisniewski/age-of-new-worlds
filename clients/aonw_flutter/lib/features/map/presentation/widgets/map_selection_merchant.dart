part of 'map_selection_overlay.dart';

extension _MapSelectionMerchantPanel on _MapSelectionPanel {
  Widget _merchantPanel(BuildContext context) {
    final compact = MapBottomDockLayout.isShortLandscape(context);
    return Column(
      key: const ValueKey('map-selection-panel'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _merchantHeader(context),
        const SizedBox(height: AonwSpacing.xs),
        Flexible(
          child: AonwHudSurface(
            elevation: AonwHudElevation.flat,
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: compact ? 4 : 10,
            ),
            child: KeyedSubtree(
              key: ValueKey(interaction.unitLogistics!.merchantSelection),
              child: SingleChildScrollView(
                key: const ValueKey('merchant-detail-scroll'),
                child: MerchantDestinationPicker(
                  mode: interaction.unitLogistics!.merchantSelection!.mode,
                  state: interaction.unitLogistics!,
                  cities: player.cities,
                  origin: unit?.coordinate,
                  compact: compact,
                  enabled: _commandsEnabled && onMerchantDestination != null,
                  onDestination: (id) => onMerchantDestination?.call(id),
                ),
              ),
            ),
          ),
        ),
        if (MapBottomDockLayout.commandOf(context) case final command?) ...[
          const SizedBox(height: AonwSpacing.xs),
          command,
        ],
      ],
    );
  }

  Widget _merchantHeader(BuildContext context) {
    final l10n = context.aonwL10n;
    final route =
        interaction.unitLogistics!.merchantSelection!.mode ==
        MerchantSelectionMode.tradeRoute;
    final title = l10n.merchantText(route ? 'routeTitle' : 'travelTitle');
    final instruction = l10n.merchantText(
      route ? 'routeInstruction' : 'travelInstruction',
    );
    return AonwHudSurface(
      key: const ValueKey('merchant-selection-header'),
      elevation: AonwHudElevation.flat,
      padding: const EdgeInsets.fromLTRB(10, 0, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: '$title · ${unit?.name ?? ''}\n$instruction',
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AonwTextStyles.bodyStrong.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
            ),
          ),
          AonwToolbarButton(
            key: const ValueKey('cancel-merchant-selection'),
            tooltip: l10n.merchantText(route ? 'cancelRoute' : 'cancelTravel'),
            icon: AonwToolbarIconData.close,
            danger: true,
            selected: true,
            onPressed: onCancelMerchantSelection,
          ),
        ],
      ),
    );
  }

  List<Widget> _merchantActions(BuildContext context) {
    final logistics = interaction.unitLogistics;
    final options = logistics?.options;
    if (!MerchantToolbarActions.supports(options)) return const [];
    final current = unitLogisticsOptionsAreCurrent(logistics, player, unit!.id);
    final futureTurns =
        interaction.actionDeck?.options?.queuedMove?.futureTurns;
    final eta = futureTurns?.toString();
    return MerchantToolbarActions.buttons(
      context,
      options: options!,
      enabled: _commandsEnabled && current,
      canCancelOrder: onCancelMerchantOrder != null,
      routeActive: _savedMerchantRoute,
      routeDestination: _merchantRouteDestination,
      travelActive: _savedMerchantTravel,
      canStartRoute: canStartMerchantRoute,
      canStartTravel: canStartMerchantTravel,
      routeFocusNode: merchantRouteFocusNode,
      travelFocusNode: merchantTravelFocusNode,
      travelEta: eta,
      onStart: onStartMerchantSelection,
      onCancelOrder: () => onCancelMerchantOrder?.call(),
    );
  }

  bool get _merchantSupported =>
      MerchantToolbarActions.supports(interaction.unitLogistics?.options);

  bool get _savedMerchantRoute =>
      _merchantSupported && unit?.merchantRouteDestinationCityId != null;

  String? get _merchantRouteDestination {
    final id = unit?.merchantRouteDestinationCityId;
    return id == null ? null : player.cityById(id)?.name;
  }

  bool get _savedMerchantTravel =>
      _merchantSupported && interaction.actionDeck?.options?.queuedMove != null;
}
