part of 'multiplayer_screen.dart';

enum _LobbyEntryMode {
  quickplay,
  publicBrowse,
  publicHost,
  privateHost,
  privateJoin,
}

final class _LobbyEntryPanel extends StatefulWidget {
  const _LobbyEntryPanel({required this.controller, required this.state});
  final MultiplayerController controller;
  final MultiplayerLobby state;
  @override
  State<_LobbyEntryPanel> createState() => _LobbyEntryPanelState();
}

final class _LobbyEntryPanelState extends State<_LobbyEntryPanel> {
  var _mode = _LobbyEntryMode.privateHost;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<_LobbyEntryMode>(
        key: const ValueKey('multiplayer-entry-mode'),
        initialValue: _mode,
        isExpanded: true,
        isDense: false,
        itemHeight: null,
        decoration: InputDecoration(
          labelText: context.aonwL10n.lobbyCopy('modeLabel'),
        ),
        items: [
          for (final mode in _LobbyEntryMode.values)
            DropdownMenuItem(
              value: mode,
              child: Text(context.aonwL10n.lobbyFlow(mode.name)),
            ),
        ],
        onChanged: widget.state.busy
            ? null
            : (mode) {
                if (mode == null) return;
                setState(() => _mode = mode);
                if (mode == _LobbyEntryMode.publicBrowse) {
                  widget.controller.loadPublicLobbies();
                }
              },
      ),
      const SizedBox(height: AonwSpacing.md),
      switch (_mode) {
        _LobbyEntryMode.publicBrowse => _PublicLobbyDirectory(
          controller: widget.controller,
          state: widget.state,
        ),
        _LobbyEntryMode.privateJoin => _InvitationJoinPanel(
          controller: widget.controller,
          busy: widget.state.busy,
        ),
        _ => _MultiplayerCreateMatchPanel(
          controller: widget.controller,
          busy: widget.state.busy,
          visibility: switch (_mode) {
            _LobbyEntryMode.quickplay => MultiplayerLobbyVisibility.quickplay,
            _LobbyEntryMode.publicHost => MultiplayerLobbyVisibility.public,
            _ => MultiplayerLobbyVisibility.private,
          },
        ),
      },
    ],
  );
}
