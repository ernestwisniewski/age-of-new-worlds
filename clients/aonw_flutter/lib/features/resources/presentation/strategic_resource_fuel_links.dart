part of 'strategic_resource_panel.dart';

final class _FuelLinks extends StatelessWidget {
  const _FuelLinks(this.actions);
  final FuelActions actions;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      if (actions.inspectDeposit case final inspect?)
        _link(context, 'inspectOil', Icons.location_on_outlined, inspect),
      if (actions.negotiateImport case final negotiate?)
        _link(context, 'importOil', Icons.swap_horiz, negotiate),
    ],
  );

  Widget _link(
    BuildContext context,
    String name,
    IconData icon,
    VoidCallback action,
  ) => OutlinedButton.icon(
    key: ValueKey('fuel-$name'),
    onPressed: action,
    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
    icon: Icon(icon, size: 18),
    label: Text(context.aonwL10n.resourceInventoryText(name)),
  );
}
