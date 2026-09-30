part of 'artifact_panel.dart';

final class _ArtifactTradeEditor extends StatefulWidget {
  const _ArtifactTradeEditor({
    required this.artifact,
    required this.counterpartPlayerIds,
    required this.playerNames,
    required this.enabled,
    required this.onAction,
    super.key,
  });

  final WorldArtifactView artifact;
  final List<String> counterpartPlayerIds;
  final Map<String, String> playerNames;
  final bool enabled;
  final ValueChanged<ArtifactActionView> onAction;

  @override
  State<_ArtifactTradeEditor> createState() => _ArtifactTradeEditorState();
}

final class _ArtifactTradeEditorState extends State<_ArtifactTradeEditor> {
  late final TextEditingController _goldController;
  String? _targetPlayerId;

  @override
  void initState() {
    super.initState();
    _goldController = TextEditingController(text: '0');
    _targetPlayerId = widget.counterpartPlayerIds.firstOrNull;
  }

  @override
  void dispose() {
    _goldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = ArtifactCopy.of(context);
    final target = _resolvedTarget;
    final canTrade = widget.enabled && target != null;
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.md,
          children: [
            Text(
              copy.artifactName(widget.artifact.kind),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            _targetField(copy, target),
            TextField(
              key: ValueKey(('artifact-trade-gold', widget.artifact.id)),
              controller: _goldController,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: copy.text(ArtifactText.offeredGold),
              ),
            ),
            OutlinedButton.icon(
              key: ValueKey(('trade-artifact', widget.artifact.id)),
              onPressed: canTrade ? _trade : null,
              icon: const Icon(Icons.swap_horiz),
              label: Text(copy.text(ArtifactText.trade)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _targetField(ArtifactCopy copy, String? target) =>
      DropdownButtonFormField<String>(
        key: ValueKey(('artifact-trade-target', widget.artifact.id)),
        initialValue: target,
        isExpanded: true,
        itemHeight: null,
        decoration: InputDecoration(
          labelText: copy.text(ArtifactText.targetPlayer),
        ),
        items: [
          for (final playerId in widget.counterpartPlayerIds)
            DropdownMenuItem(
              value: playerId,
              child: Text(copy.participant(playerId, widget.playerNames)),
            ),
        ],
        onChanged: widget.enabled
            ? (value) => setState(() => _targetPlayerId = value)
            : null,
      );

  String? get _resolvedTarget =>
      widget.counterpartPlayerIds.contains(_targetPlayerId)
      ? _targetPlayerId
      : null;

  void _trade() {
    final target = _resolvedTarget;
    final gold = int.tryParse(_goldController.text);
    if (target == null || gold == null || gold < 0) return;
    widget.onAction(
      TradeArtifactActionView(
        targetPlayerId: target,
        offeredArtifactId: widget.artifact.id,
        offeredGold: gold,
      ),
    );
  }
}
