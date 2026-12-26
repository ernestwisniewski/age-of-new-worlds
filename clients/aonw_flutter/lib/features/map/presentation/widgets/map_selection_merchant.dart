part of 'map_selection_overlay.dart';

extension _MapSelectionMerchantPanel on _MapSelectionPanel {
  Widget _merchantPanel(BuildContext context) {
    // On small phones the instruction alone can fill the enlarged list.
    // Keep it in the header tooltip, as in short landscape windows.
    final height =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical;
    final compact =
        MapBottomDockLayout.isShortLandscape(context) ||
        (AonwHudFrame.reservesMenu(context) &&
            height < 720 &&
            MediaQuery.textScalerOf(context).scale(14) > 21);
    final logistics = interaction.unitLogistics!;
    final selection = logistics.merchantSelection!;
    final l10n = context.aonwL10n;
    final route = selection.mode == MerchantSelectionMode.tradeRoute;
    final title = l10n.merchantText(route ? 'routeTitle' : 'travelTitle');
    final instruction = l10n.merchantText(
      route ? 'routeInstruction' : 'travelInstruction',
    );
    final cancel = l10n.merchantText(route ? 'cancelRoute' : 'cancelTravel');
    const cancelKey = ValueKey('cancel-merchant-selection');
    return _SelectionList(
      headerKey: const ValueKey('merchant-selection-header'),
      title: title,
      tooltip: '$title · ${unit?.name ?? ''}\n$instruction',
      icon: route ? AonwToolbarIconData.route : AonwToolbarIconData.move,
      close: AonwHudFrame.reservesMenu(context)
          ? _selectionListClose(cancelKey, cancel, onCancelMerchantSelection)
          : AonwToolbarButton(
              key: cancelKey,
              tooltip: cancel,
              icon: AonwToolbarIconData.close,
              danger: true,
              selected: true,
              onPressed: onCancelMerchantSelection,
            ),
      footer: MapBottomDockLayout.commandOf(context),
      rows: KeyedSubtree(
        key: ValueKey(selection),
        child: SingleChildScrollView(
          key: const ValueKey('merchant-detail-scroll'),
          child: MerchantDestinationPicker(
            mode: selection.mode,
            state: logistics,
            cities: player.cities,
            origin: unit?.coordinate,
            compact: compact,
            enabled: _commandsEnabled && onMerchantDestination != null,
            onDestination: (id) => onMerchantDestination?.call(id),
          ),
        ),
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
