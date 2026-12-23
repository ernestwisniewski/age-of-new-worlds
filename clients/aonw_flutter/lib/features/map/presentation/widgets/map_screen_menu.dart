part of 'map_screen.dart';

final class _MapMenuButton extends StatelessWidget {
  const _MapMenuButton({
    required this.enabled,
    required this.controller,
    required this.onReturnToMenu,
  });

  final bool enabled;
  final MapPresentationController controller;
  final VoidCallback onReturnToMenu;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AonwRadii.panel);
    // Keep the 44 px hit target while the visible button starts at the
    // top resource strip's 10 px inset. Leave room for enlarged text.
    return MergeSemantics(
      child: Tooltip(
        message: context.aonwL10n.backToMenu,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 72,
            minHeight: 44,
            maxHeight: 44,
          ),
          child: Stack(
            children: [
              _face(radius),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const ValueKey('map-menu'),
                    onTap: enabled ? () => _open(context) : null,
                    borderRadius: radius,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _face(BorderRadius radius) {
    final color = enabled
        ? AonwColorTokens.brand
        : AonwColorTokens.textTertiary;
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 3),
      child: Material(
        color: AonwColorTokens.background.withAlpha(205),
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AonwColorTokens.surface.withAlpha(210),
            borderRadius: radius,
            border: Border.all(color: color.withAlpha(110)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(
                    '✕',
                    style: AonwTextStyles.actionLabel.copyWith(
                      fontFamilyFallback: const [
                        'Zapf Dingbats',
                        'DejaVu Sans',
                      ],
                      fontSize: 13,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'MENU',
                  style: AonwTextStyles.actionLabel.copyWith(
                    fontSize: 10,
                    color: AonwColorTokens.brandLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final connection = controller.networkConnection;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _MapExitDialog(
          controller: controller,
          connection: connection,
          onReturnToMenu: onReturnToMenu,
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
          background: AonwColorTokens.surface,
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
