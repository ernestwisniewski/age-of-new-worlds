import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';
import 'player_status.dart';

part 'player_avatar_badges.dart';
part 'player_rail_layout.dart';
part 'online_player_tile.dart';

final class PlayerRail extends StatelessWidget {
  const PlayerRail({
    required this.player,
    required this.selectedId,
    required this.onSelect,
    this.online = false,
    super.key,
  });
  final PlayerMapView player;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final grouped =
        !online &&
        player.participants.length > 2 &&
        AonwHudFrame.reservesMenu(context) &&
        !MediaQuery.accessibleNavigationOf(context) &&
        MediaQuery.textScalerOf(context).scale(14) <= 14;
    return MapGamepadRegion(
      section: MapHudSection.rightPlayers,
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, participant) in player.participants.indexed) ...[
              if (!online && index == 1) _divider(grouped),
              _tile(context, participant, grouped: grouped && index > 0),
            ],
          ],
        ),
      ),
    );
  }

  // Below the divider, share the archived 8 px gap equally between adjacent
  // targets. Otherwise the extra padding pushes every rival 6 px lower.
  Widget _divider(bool grouped) => Padding(
    padding: EdgeInsets.only(
      top: _gap - _avatarInset(player, 0),
      bottom: grouped ? _gap / 2 : _gap - _avatarInset(player, 1),
    ),
    child: Container(width: 1, height: _gap, color: const Color(0xFF2A2A40)),
  );

  Widget _tile(
    BuildContext context,
    MatchParticipantView participant, {
    required bool grouped,
  }) {
    final selected = selectedId == participant.id;
    final tap = onSelect == null ? null : () => onSelect!(participant.id);
    return online
        ? _OnlinePlayerTile(
            player: player,
            participant: participant,
            selected: selected,
            compact:
                playerRailWidth(MediaQuery.sizeOf(context), online: true) ==
                _target,
            onTap: tap,
          )
        : _Avatar(
            grouped: grouped,
            player: player,
            participant: participant,
            selected: selected,
            onTap: tap,
          );
  }
}

final class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.grouped,
    required this.player,
    required this.participant,
    required this.selected,
    required this.onTap,
  });
  final PlayerMapView player;
  final MatchParticipantView participant;
  final bool selected;
  final bool grouped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final own = participant.id == player.actorPlayerId;
    final l10n = context.aonwL10n;
    final status = playerStatus(player, participant.id, l10n);
    final name = participant.name.trim();
    return Tooltip(
      message: '$name · $status',
      child: Semantics(
        label:
            '$name · ${l10n.countryName(participant.country.name)} · $status',
        selected: selected,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('player-avatar-${participant.id}'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: _target,
              height: grouped ? (own ? _active : _other) + _gap : _target,
              child: Center(child: _visual(own)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _visual(bool own) {
    final size = own ? _active : _other;
    final name = participant.name.trim();
    final finished =
        own &&
        (player.turnView.ownSubmitted ||
            player.turnView.ownState == RecipientTurnStateView.finished);
    final avatar = Container(
      key: ValueKey('player-circle-${participant.id}'),
      width: size,
      height: size,
      decoration: _decoration(own, finished),
      alignment: Alignment.center,
      child: finished
          ? const AonwToolbarIcon(
              AonwToolbarIconData.checkCircle,
              color: Colors.white,
              size: 20,
            )
          : Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
                fontSize: own ? 18 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (own) avatar else Opacity(opacity: 0.72, child: avatar),
        ..._badges(own, finished),
      ],
    );
  }

  List<Widget> _badges(bool own, bool finished) => [
    if (own && !finished && !player.turnView.outcome.isTerminal)
      Positioned(
        bottom: 0,
        right: 0,
        child: _AvatarBadge(
          active: true,
          color: Color.lerp(Color(participant.colorValue), Colors.white, 0.45)!,
        ),
      ),
    if (!own)
      if (player.diplomacy.relationWith(participant.id) case final relation?)
        Positioned(
          top: -1,
          left: -1,
          child: _AvatarBadge(color: playerRelationColor(relation.status)),
        ),
  ];

  ShapeDecoration _decoration(bool own, bool finished) => ShapeDecoration(
    color: Color(participant.colorValue),
    shape: CircleBorder(
      side: BorderSide(
        color: selected
            ? AonwColorTokens.brand
            : AonwColorTokens.brand.withAlpha(own ? 150 : 70),
        width: selected || own ? 2.5 : 1.5,
      ),
    ),
    shadows: own && !finished
        ? [
            BoxShadow(
              color: AonwColorTokens.copper.withAlpha(90),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ]
        : null,
  );
}
