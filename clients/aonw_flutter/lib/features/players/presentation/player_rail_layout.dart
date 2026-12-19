part of 'player_rail.dart';

double playerRailWidth(Size size, {required bool online}) =>
    online &&
        size.width >= 620 &&
        !(size.height < 520 && size.width > size.height)
    ? 140
    : 48;

const _target = AonwSizes.minimumInteractive;
const _gap = 8.0;
const _active = 44.0;
const _other = 34.0;

double _avatarInset(PlayerMapView player, int index) {
  final own = player.participants[index].id == player.actorPlayerId;
  return (_target - (own ? _active : _other)) / 2;
}

/// Position the painted avatar at the same inset as the archived HUD.
/// The larger touch target extends into the surrounding margin.
final class PlayerRailLayout {
  const PlayerRailLayout._(this.width, this.right, this.panelTop, double inset)
    : top = panelTop - inset;

  final double width;
  final double right;
  final double panelTop;
  final double top;

  factory PlayerRailLayout.resolve(
    BuildContext context,
    PlayerMapView player, {
    required bool online,
  }) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final width = playerRailWidth(size, online: online);
    if (online) {
      final compact = width == _target;
      return PlayerRailLayout._(
        width,
        padding.right + (compact ? 8 - (_target - 40) / 2 : 12),
        padding.top + (compact ? 86 : 70),
        (_target - (compact ? 40 : 32)) / 2,
      );
    }
    final safeWidth = size.width - padding.horizontal;
    final safeHeight = size.height - padding.vertical;
    final compact =
        safeWidth < 700 || safeHeight < 520 && safeWidth > safeHeight;
    return PlayerRailLayout._(
      width,
      padding.right + (compact ? 10 : 12) - (_target - _active) / 2,
      AonwHudSideMenuLayout.top(context),
      player.participants.isEmpty ? 0 : _avatarInset(player, 0),
    );
  }
}
