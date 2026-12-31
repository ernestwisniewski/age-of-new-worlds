part of 'map_supply_disruptions.dart';

typedef SupplyBypassCallbacks = ({
  Future<SupplyBypassResult?> Function(
    bool Function() active,
    SupplyBypassResult? previous,
  )
  find,
  void Function(SupplyBypassChoice choice) preview,
});

final class _SupplyBypassPicker extends StatefulWidget {
  const _SupplyBypassPicker({required this.callbacks, required this.close});

  final SupplyBypassCallbacks callbacks;
  final _CloseReport close;

  @override
  State<_SupplyBypassPicker> createState() => _SupplyBypassPickerState();
}

final class _SupplyBypassPickerState extends State<_SupplyBypassPicker> {
  SupplyBypassResult? _result;
  bool _searching = false;
  bool _failed = false;

  Future<void> _search() async {
    if (_searching) return;
    final route = ModalRoute.of(context);
    bool active() => mounted && route?.isCurrent == true;
    setState(() => _searching = true);
    final result = await widget.callbacks.find(active, _result);
    if (!mounted) return;
    setState(() {
      if (result != null) _result = result;
      _failed = result == null;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final result = _result;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result == null || result.next != null) _findButton(l10n),
          if (_failed)
            Text(l10n.supplyBypassChanged, style: AonwTextStyles.body),
          if (result != null) ..._results(result, l10n),
        ],
      ),
    );
  }

  Iterable<Widget> _results(
    SupplyBypassResult result,
    AonwLocalizations l10n,
  ) sync* {
    if (result.choices.isNotEmpty) {
      yield Text(l10n.supplyBypassWorkers, style: AonwTextStyles.bodyStrong);
      for (final choice in result.choices) {
        yield _option(choice, l10n);
      }
    } else if (result.next == null) {
      yield Text(
        result.available == 0
            ? l10n.supplyBypassNoWorkers
            : l10n.supplyBypassUnavailable,
        style: AonwTextStyles.body,
      );
    }
  }

  Widget _findButton(AonwLocalizations l10n) => TextButton.icon(
    key: const ValueKey('supply-find-bypass'),
    onPressed: _searching ? null : _search,
    icon: _searching
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.add_road),
    label: Text(
      _result == null ? l10n.supplyBypassFind : l10n.supplyBypassMore,
    ),
  );

  Widget _option(SupplyBypassChoice choice, AonwLocalizations l10n) {
    final (:worker, :plan) = choice;
    final target = plan.bypass!;
    final origin = worker.coordinate;
    final details = [
      l10n.workerBypassTarget(plan.destinationName, target.col, target.row),
      l10n.workerBypassRestored(plan.restoredUnits),
      '${l10n.turnCountLabel(plan.turns)} · ${l10n.workerRoadSegments(plan.buildHexes.length)}',
      if (plan.gold > 0 || plan.supply > 0)
        l10n.empireRoadBenefit(plan.gold, plan.supply),
    ];
    return TextButton(
      key: ValueKey(('supply-bypass-worker', worker.id)),
      onPressed: () => widget.close(() => widget.callbacks.preview(choice)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_unitName(worker, l10n)} · (${origin.col}, ${origin.row})',
                  style: AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  ),
                ),
                Text(details.join('\n'), style: AonwTextStyles.body),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
  }
}
