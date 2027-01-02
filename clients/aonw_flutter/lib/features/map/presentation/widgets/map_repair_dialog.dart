import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_dialog_header.dart';
import '../../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../../l10n/l10n.dart';
import '../../../workers/presentation/worker_copy.dart';
import '../../application/game_session_state.dart';
import '../../application/map_coordinator.dart'
    show WorkerRoadChoice, WorkerRoadSearch;
import '../../read_model/player_map_view.dart';
import '../map_presentation_controller.dart';

enum RepairPriority {
  army,
  economy,
  shortage,
  speed;

  String label(AonwLocalizations l10n) => switch (this) {
    army => l10n.roadRepairPriorityArmy,
    economy => l10n.roadRepairPriorityEconomy,
    shortage => l10n.repairPriorityShortage,
    speed => l10n.routePrioritySpeed,
  };

  int compare(WorkerRoadChoice a, WorkerRoadChoice b) {
    final units = b.plan.restoredUnits.compareTo(a.plan.restoredUnits);
    final cities = b.plan.restoredCities.compareTo(a.plan.restoredCities);
    final turns = a.plan.turns.compareTo(b.plan.turns);
    final bonus = b.plan.tileBonus.compareTo(a.plan.tileBonus);
    final output = (b.plan.fieldRepair?.amountPerTurn ?? 0).compareTo(
      a.plan.fieldRepair?.amountPerTurn ?? 0,
    );
    final deficit =
        (b.plan.fieldRepair?.shortage == true ? 1 : 0) -
        (a.plan.fieldRepair?.shortage == true ? 1 : 0);
    final criteria = switch (this) {
      army => [units, cities, deficit, bonus, output, turns],
      economy => [cities, bonus, output, deficit, units, turns],
      shortage => [deficit, bonus, output, turns, cities, units],
      speed => [turns, units, cities, deficit, bonus, output],
    };
    for (final value in criteria) {
      if (value != 0) return value;
    }
    return _tieBreak(a, b);
  }

  int _tieBreak(WorkerRoadChoice a, WorkerRoadChoice b) {
    final worker = a.worker.id.compareTo(b.worker.id);
    if (worker != 0) return worker;
    final left = a.plan.path.last;
    final right = b.plan.path.last;
    if (left.col != right.col) return left.col.compareTo(right.col);
    if (left.row != right.row) return left.row.compareTo(right.row);
    return (a.plan.fieldRepair?.improvement.name ?? '').compareTo(
      b.plan.fieldRepair?.improvement.name ?? '',
    );
  }
}

Future<WorkerRoadChoice?> showRepairPlanner(
  BuildContext context,
  MapPresentationController owner,
  GameSessionReady expected,
) => showDialog<WorkerRoadChoice>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(AonwSpacing.md),
    constraints: const BoxConstraints(maxWidth: 480),
    child: AonwModalSurface(
      child: ListenableBuilder(
        listenable: owner,
        builder: (context, _) => _RepairDialog(
          controller: owner,
          expected: expected,
          current: owner.canPlanRepairs(expected),
        ),
      ),
    ),
  ),
);

final class _RepairDialog extends StatefulWidget {
  const _RepairDialog({
    required this.controller,
    required this.expected,
    required this.current,
  });

  final MapPresentationController controller;
  final GameSessionReady expected;
  final bool current;

  @override
  State<_RepairDialog> createState() => _RepairDialogState();
}

final class _RepairDialogState extends State<_RepairDialog> {
  RepairPriority _priority = RepairPriority.army;
  WorkerRoadSearch? _result;
  bool _searching = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.expected.recipient.damagedRoads.isEmpty) {
      _priority = RepairPriority.shortage;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_search());
    });
  }

  Future<void> _search() async {
    final route = ModalRoute.of(context);
    bool active() => mounted && route?.isCurrent == true && widget.current;
    if (!active()) return;
    setState(() => _searching = true);
    final result = await widget.controller.findRoadRepairs(
      widget.expected,
      active,
      _result,
    );
    if (!active()) return;
    setState(() {
      if (result != null) _result = result;
      _failed = result == null;
      _searching = false;
    });
  }

  void _close([WorkerRoadChoice? choice]) {
    if (ModalRoute.isCurrentOf(context) == true) {
      Navigator.pop(context, choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return SingleChildScrollView(
      key: const ValueKey('road-repair-planner'),
      padding: const EdgeInsets.all(AonwSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.sm,
        children: [
          AonwDialogHeader(
            title: l10n.roadRepairFind,
            closeKey: const ValueKey('road-repair-close'),
            closeTooltip: l10n.cancelDialog,
            onClose: _close,
          ),
          if (!widget.current)
            Text(
              l10n.workerFailure('staleRevision'),
              style: AonwTextStyles.body,
            )
          else
            ..._results(l10n),
        ],
      ),
    );
  }

  Iterable<Widget> _results(AonwLocalizations l10n) sync* {
    final result = _result;
    if (_failed) {
      yield Text(
        l10n.workerFailure('requestFailed'),
        style: AonwTextStyles.body,
      );
    }
    if (result != null && result.choices.isNotEmpty) {
      final choices = result.choices.toList()..sort(_priority.compare);
      yield Text(l10n.supplyBypassWorkers, style: AonwTextStyles.bodyStrong);
      yield _priorities(l10n);
      for (final choice in choices) {
        yield _option(choice, l10n);
      }
    } else if (result != null && result.next == null) {
      yield Text(_unavailable(l10n, result), style: AonwTextStyles.body);
    }
    yield* _searchControls(l10n, result);
  }

  Iterable<Widget> _searchControls(
    AonwLocalizations l10n,
    WorkerRoadSearch? result,
  ) sync* {
    if (_searching) {
      yield const LinearProgressIndicator();
    } else if (result?.next != null || _failed) {
      yield TextButton(
        key: const ValueKey('road-repair-more'),
        onPressed: _search,
        child: Text(_failed ? l10n.roadRepairFind : l10n.supplyBypassMore),
      );
    }
  }

  String _unavailable(AonwLocalizations l10n, WorkerRoadSearch result) {
    final player = widget.expected.recipient;
    if (player.repairSites.every(player.repairWorkers.containsKey)) {
      return l10n.roadRepairAllAssigned;
    }
    return result.available == 0
        ? l10n.supplyBypassNoWorkers
        : l10n.roadRepairUnavailable;
  }

  Widget _priorities(AonwLocalizations l10n) => Semantics(
    label: l10n.routePriorityLabel,
    child: Wrap(
      spacing: AonwSpacing.xs,
      children: [
        for (final priority in RepairPriority.values)
          if (_showPriority(priority))
            ChoiceChip(
              key: ValueKey(('road-repair-priority', priority.name)),
              selected: _priority == priority,
              onSelected: (_) => setState(() => _priority = priority),
              label: Text(priority.label(l10n)),
            ),
      ],
    ),
  );

  bool _showPriority(RepairPriority priority) {
    final player = widget.expected.recipient;
    return switch (priority) {
      RepairPriority.army => player.damagedRoads.isNotEmpty,
      RepairPriority.shortage => player.damagedImprovements.isNotEmpty,
      _ => true,
    };
  }

  Widget _option(WorkerRoadChoice choice, AonwLocalizations l10n) {
    final (:worker, :plan) = choice;
    final copy = WorkerCopy.fromLocalizations(l10n);
    final origin = worker.coordinate;
    final name =
        worker.name.isEmpty || worker.name.toLowerCase() == worker.kind.name
        ? l10n.presentationName(worker.kind.name)
        : worker.name;
    return TextButton(
      key: ValueKey((
        plan.fieldRepair == null
            ? 'road-repair-preview'
            : 'improvement-repair-preview',
        worker.id,
        plan.path.last,
      )),
      onPressed: _searching ? null : () => _close(choice),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name (${origin.col}, ${origin.row}) → ${copy.roadTarget(plan)}',
                  style: AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  ),
                ),
                Text(
                  [
                    copy.roadTime(plan),
                    ...copy.repairBenefits(plan),
                  ].join(' · '),
                  style: AonwTextStyles.body,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
  }
}
