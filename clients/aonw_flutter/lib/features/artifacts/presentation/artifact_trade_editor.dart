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
  void didUpdateWidget(_ArtifactTradeEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.counterpartPlayerIds.contains(_targetPlayerId)) {
      _targetPlayerId = null;
    }
  }

  @override
  void dispose() {
    _goldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.counterpartPlayerIds.isEmpty) {
      return Text(
        context.aonwL10n.diplomacyText('noContacts'),
        style: AonwTextStyles.bodySmall,
      );
    }
    final copy = ArtifactCopy.of(context);
    final target = _targetPlayerId;
    final gold = _gold;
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
              style: AonwTextStyles.cardTitle,
            ),
            // Close an open menu when its snapshot of recipients goes stale.
            KeyedSubtree(
              key: ValueKey(Object.hashAll(widget.counterpartPlayerIds)),
              child: _targetField(copy, target),
            ),
            _goldField(context, copy, gold),
            if (target != null && gold != null)
              Text(
                context.aonwL10n.artifactTransferSummary(
                  copy.participant(target, widget.playerNames),
                  copy.artifactName(widget.artifact.kind),
                  gold,
                ),
                key: ValueKey((
                  'artifact-transfer-summary',
                  widget.artifact.id,
                )),
                style: AonwTextStyles.bodyStrong.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                key: ValueKey(('trade-artifact', widget.artifact.id)),
                onPressed: widget.enabled && target != null && gold != null
                    ? () => _trade(target, gold)
                    : null,
                icon: const Icon(Icons.arrow_forward),
                label: Text(copy.text(ArtifactText.trade)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goldField(BuildContext context, ArtifactCopy copy, int? gold) =>
      TextField(
        key: ValueKey(('artifact-trade-gold', widget.artifact.id)),
        controller: _goldController,
        enabled: widget.enabled,
        onChanged: (_) => setState(() {}),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: aonwDialogField(copy.text(ArtifactText.offeredGold))
            .copyWith(
              errorText: gold == null
                  ? context.aonwL10n.artifactFailure('artifactTradeGoldInvalid')
                  : null,
              errorMaxLines: 5,
            ),
      );

  Widget _targetField(ArtifactCopy copy, String? target) =>
      DropdownButtonFormField<String>(
        key: ValueKey(('artifact-trade-target', widget.artifact.id)),
        initialValue: target,
        isExpanded: true,
        itemHeight: null,
        decoration: aonwDialogField(copy.text(ArtifactText.targetPlayer)),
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

  int? get _gold => int.tryParse(_goldController.text);

  void _trade(String target, int gold) {
    // A delayed tap must never send a different gift from the one shown.
    if (!mounted ||
        !widget.enabled ||
        _targetPlayerId != target ||
        !widget.counterpartPlayerIds.contains(target) ||
        _gold != gold) {
      return;
    }
    widget.onAction(
      TradeArtifactActionView(
        targetPlayerId: target,
        offeredArtifactId: widget.artifact.id,
        offeredGold: gold,
      ),
    );
  }
}
