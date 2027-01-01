part of 'empire_browser.dart';

/// Presentation choices for one visit and its return trips. The HUD scopes
/// the visit to the current player and turn. Game data always comes from a
/// fresh overview, and the mounted browser owns both controllers.
final class EmpireBrowserMemory {
  _Filter? _filter;
  var _unitFilter = _UnitFilter.all;
  var _sort = _CitySort.population;
  var _ascending = false;
  var _allPriorities = false;
  var _query = '';
  var _offset = 0.0;
  final _storage = PageStorageBucket();

  void _select(_Filter option) {
    if (option == _Filter.readyUnits) {
      _filter = _Filter.units;
      _unitFilter = _UnitFilter.ready;
    } else {
      _filter = _filter == option ? null : option;
      _unitFilter = _UnitFilter.all;
    }
  }

  Iterable<EmpireCitySummaryView> _cityRows(
    List<EmpireCitySummaryView> cities,
  ) => switch (_filter) {
    _Filter.idleCities => cities.where((city) => !city.producing),
    _Filter.noFood => cities.where((city) => city.noFoodDeposit),
    _Filter.noOutput => cities.where((city) => city.orderWithoutOutput),
    _ => cities,
  };

  // A command may have resolved the last item in the selected category.
  // Never leave an active filter or search whose controls have disappeared.
  void _revalidate(
    EmpireOverviewView view,
    PlayerMapView player,
    EmpireCommitments commitments,
    List<_SupplyIssue> supply,
  ) {
    _checkReports(commitments, supply);
    switch (_filter) {
      case _Filter.exposure:
        final exposure = EmpireExposure.forPlayer(player, view);
        if (exposure.cityIds.isEmpty && exposure.unitIds.isEmpty) _reset(null);
      case _Filter.units:
        _restoreUnits(view);
      case _Filter.cities ||
          _Filter.idleCities ||
          _Filter.noFood ||
          _Filter.noOutput:
        _restoreCities(view);
      default:
        break;
    }
  }

  bool _checkReports(EmpireCommitments report, List<_SupplyIssue> supply) {
    final resolved = switch (_filter) {
      _Filter.commitments => report.partners.isEmpty,
      _Filter.supply => supply.isEmpty,
      _ => false,
    };
    if (!resolved) return false;
    _reset(null);
    return true;
  }

  void _restoreCities(EmpireOverviewView view) {
    final rows = _cityRows(view.cities);
    if (rows.isEmpty) {
      _reset(view.cities.isEmpty ? null : _Filter.cities);
    } else if (rows.length == 1) {
      _query = '';
    }
  }

  void _restoreUnits(EmpireOverviewView view) {
    if (view.units.isEmpty) {
      _reset(null);
    } else if (_unitFilter.work != null &&
        !view.units.any((row) => row.work == _unitFilter.work)) {
      _reset(_Filter.units);
    } else if (view.units.length == 1) {
      _query = '';
    }
  }

  void _reset(_Filter? fallback) {
    _filter = fallback;
    _unitFilter = _UnitFilter.all;
    _query = '';
    _offset = 0;
  }
}
