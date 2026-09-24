part of 'multiplayer_screen.dart';

final class _InvitationJoinPanel extends StatefulWidget {
  const _InvitationJoinPanel({required this.controller, required this.busy});
  final MultiplayerController controller;
  final bool busy;
  @override
  State<_InvitationJoinPanel> createState() => _InvitationJoinPanelState();
}

final class _InvitationJoinPanelState extends State<_InvitationJoinPanel> {
  final _code = TextEditingController();
  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AonwPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('multiplayer-invitation-code'),
          controller: _code,
          enabled: !widget.busy,
          maxLength: 128,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: context.aonwL10n.lobbyCopy('code'),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _join(),
        ),
        FilledButton.icon(
          key: const ValueKey('multiplayer-join-invitation'),
          onPressed: widget.busy || _code.text.trim().isEmpty ? null : _join,
          icon: const Icon(Icons.login),
          label: Text(context.aonwL10n.lobbyCopy('joinPrivate')),
        ),
      ],
    ),
  );
  void _join() {
    if (!widget.busy && _code.text.trim().isNotEmpty) {
      widget.controller.joinInvitation(_code.text);
    }
  }
}

final class _LobbyInvitation extends StatelessWidget {
  const _LobbyInvitation({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(context.aonwL10n.lobbyCopy('inviteIntro')),
      SelectableText(code, key: const ValueKey('multiplayer-share-code')),
      OutlinedButton.icon(
        key: const ValueKey('multiplayer-copy-invitation'),
        onPressed: () => _copy(context),
        icon: const Icon(Icons.copy),
        label: Text(context.aonwL10n.lobbyCopy('copy')),
      ),
    ],
  );
  Future<void> _copy(BuildContext context) async {
    var message = 'copied';
    try {
      await Clipboard.setData(ClipboardData(text: code));
    } on Object {
      message = 'copyFailed';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.aonwL10n.lobbyCopy(message))),
      );
    }
  }
}
