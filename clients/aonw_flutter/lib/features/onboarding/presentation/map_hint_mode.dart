part of 'map_hint_menu.dart';

/// Show one instruction for the active map interaction. A targeting mode
/// takes priority over suggestions about the currently selected unit.
enum MapHintMode {
  movement,
  attack,
  forecast,
  workedHexes,
  expansion,
  tradeRoute,
  travelToCity,
  workerImprovement;

  static MapHintMode? forSession(GameSessionReady state) {
    final interaction = state.interaction;
    // Tapping an enemy while moving also opens a forecast.
    if (interaction.combat case CombatState(preview: _?, lastExecution: null)) {
      return forecast;
    }
    if (interaction.attackTargeting != null) return attack;
    final selection = _selectionHint(state);
    if (selection != null) return selection;
    if (interaction.moveTargeting || interaction.route != null) return movement;
    return _suggestImprovement(state) ? workerImprovement : null;
  }

  static MapHintMode? _selectionHint(GameSessionReady state) {
    final interaction = state.interaction;
    if (interaction.city?.managementMode case final mode?) {
      return switch (mode) {
        CityManagementMode.workedHexes => workedHexes,
        CityManagementMode.expansion => expansion,
      };
    }
    if (interaction.unitLogistics?.merchantSelection case final selection?) {
      return switch (selection.mode) {
        MerchantSelectionMode.tradeRoute => tradeRoute,
        MerchantSelectionMode.travelToCity => travelToCity,
      };
    }
    return null;
  }

  static bool _suggestImprovement(GameSessionReady state) {
    final interaction = state.interaction;
    final worker = interaction.worker;
    return worker != null &&
        worker.unitId == interaction.selectedUnitId &&
        !worker.loading &&
        !worker.actionsOpen &&
        interaction.selectionCommandsReady &&
        !interaction.hasExclusiveOrder &&
        canOpenWorkerActions(state);
  }

  _ModeHint _hint(AonwLocalizations text) => switch (this) {
    MapHintMode.movement => (
      title: text.modeBannerMoveTargetingTitle,
      body: text.helpMapBody,
      icon: AonwToolbarIconData.move,
    ),
    MapHintMode.attack || MapHintMode.forecast => (
      title: text.modeBannerAttackTargetingTitle,
      body: this == MapHintMode.attack
          ? text.combatAttackInstructionEmpty
          : text.combatAttackInstructionSelected,
      icon: AonwToolbarIconData.attack,
    ),
    MapHintMode.workedHexes => (
      title: text.cityText('workedHexes'),
      body: text.cityText('workedHexHint'),
      icon: AonwToolbarIconData.workedHexes,
    ),
    MapHintMode.expansion => (
      title: text.cityText('expansion'),
      body: text.cityText('expansionHint'),
      icon: AonwToolbarIconData.growth,
    ),
    MapHintMode.tradeRoute => (
      title: text.merchantText('routeTitle'),
      body: text.merchantText('routeInstruction'),
      icon: AonwToolbarIconData.commerce,
    ),
    MapHintMode.travelToCity => (
      title: text.merchantText('travelTitle'),
      body: text.merchantText('travelInstruction'),
      icon: AonwToolbarIconData.route,
    ),
    MapHintMode.workerImprovement => (
      title: text.workerText('openActions'),
      body: text.modeBannerWorkerImproveTileInstruction,
      icon: AonwToolbarIconData.improvement,
    ),
  };
}
