part of 'map_screen.dart';

extension _GameMenu on _ReadyMap {
  Widget _menu(VoidCallback? onToggle) => MapGamepadRegion(
    section: MapHudSection.menu,
    child: FirstTurnGuideTarget(
      anchor: FirstTurnGuideAnchor.menu,
      child: Builder(
        builder: (context) => IconButton(
          key: const ValueKey('open-settings'),
          tooltip: context.aonwL10n.gameMenuTitle,
          onPressed: onToggle,
          style: IconButton.styleFrom(
            foregroundColor: AonwColorTokens.textPrimary,
            backgroundColor: Colors.transparent,
            fixedSize: const Size.square(AonwSizes.minimumInteractive),
            visualDensity: VisualDensity.standard,
          ).copyWith(side: AonwMapStyle.iconSide),
          icon: const Icon(Icons.menu_rounded, size: 22),
        ),
      ),
    ),
  );

  bool get _canExit =>
      interactionEnabled &&
      !_blocksGameplay &&
      !localSave.inFlight &&
      !localAiTurn.blocksGameplay &&
      !turnAction.inFlight &&
      !interaction.movementPending;

  void _confirmExit(BuildContext context) {
    final connection = controller.networkConnection;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _MapExitDialog(
          controller: controller,
          connection: connection,
          onReturnToMenu: onReturnToMenu!,
        ),
      ),
    );
  }
}

final class _MapExitDialog extends StatefulWidget {
  const _MapExitDialog({
    required this.controller,
    required this.connection,
    required this.onReturnToMenu,
  });

  final MapPresentationController controller;
  final NetworkGameConnectionView connection;
  final VoidCallback onReturnToMenu;

  @override
  State<_MapExitDialog> createState() => _MapExitDialogState();
}

final class _MapExitDialogState extends State<_MapExitDialog> {
  bool _saving = false;
  LocalSaveFailureViewCode? _failure;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failure = null;
    });
    final saved = await widget.controller.saveLocalGameAndWait();
    if (!mounted) return;
    if (saved) {
      _exit();
      return;
    }
    setState(() {
      _saving = false;
      _failure =
          switch (widget.controller.state) {
            GameSessionReady(:final localSave) => localSave.failure,
            _ => null,
          } ??
          LocalSaveFailureViewCode.unavailable;
    });
  }

  void _exit() {
    Navigator.of(context).pop();
    widget.onReturnToMenu();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final online =
        widget.connection.phase != NetworkGameConnectionPhase.inactive;
    return PopScope(
      canPop: !_saving,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: AonwHudSurface(
          maxWidth: 384,
          elevation: AonwHudElevation.modal,
          opaque: true,
          ornamented: true,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(l10n, online),
                const SizedBox(height: 10),
                Text(
                  online
                      ? l10n.networkPhase(widget.connection.phase.name)
                      : l10n.unsavedGameWarning,
                  textAlign: TextAlign.center,
                ),
                if (_failure case final failure?)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.saveFailure(failure.name),
                      key: const ValueKey('map-exit-error'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                ..._actions(l10n, online),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(AonwLocalizations l10n, bool online) => Column(
    spacing: 6,
    children: [
      if (widget.controller.state case GameSessionReady(
        :final recipient,
      ) when !online)
        Text(
          l10n.turnSummary('label', recipient.turn, 0, 0),
          key: const ValueKey('map-exit-turn'),
          style: AonwTextStyles.brandSubtitle,
        ),
      Semantics(
        header: true,
        child: Text(
          l10n.backToMenu,
          style: AonwTextStyles.screenTitle,
          textAlign: TextAlign.center,
        ),
      ),
      const AonwGoldDivider(width: 168),
    ],
  );

  List<Widget> _actions(AonwLocalizations l10n, bool online) => [
    if (!online) ...[
      FilledButton.icon(
        key: const ValueKey('map-save-exit'),
        onPressed: _saving ? null : _save,
        icon: Icon(
          _saving ? Icons.hourglass_top : Icons.save_outlined,
          size: 18,
        ),
        label: Text(
          _saving ? l10n.savingGame : l10n.saveAndExit,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: 8),
    ],
    OutlinedButton.icon(
      key: const ValueKey('map-exit'),
      onPressed: _saving ? null : _exit,
      icon: Icon(online ? Icons.logout : Icons.warning_amber_rounded, size: 18),
      style: online
          ? null
          : OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(
                color: Theme.of(context).colorScheme.error.withAlpha(145),
              ),
            ),
      label: Text(
        online ? l10n.backToMenu : l10n.exitWithoutSaving,
        textAlign: TextAlign.center,
      ),
    ),
    TextButton(
      key: const ValueKey('map-exit-cancel'),
      onPressed: _saving ? null : () => Navigator.pop(context),
      child: Text(l10n.cancelDialog),
    ),
  ];
}
