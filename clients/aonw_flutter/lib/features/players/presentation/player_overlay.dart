import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import 'player_rail.dart';
import 'player_status.dart';

final class PlayerOverlay extends StatelessWidget {
  const PlayerOverlay({
    required this.player,
    required this.selectedId,
    required this.onSelect,
    required this.onClose,
    this.onDiplomacy,
    this.online = false,
    super.key,
  });
  final PlayerMapView player;
  final bool online;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final VoidCallback onClose;
  final ValueChanged<String>? onDiplomacy;

  @override
  Widget build(BuildContext context) {
    if (AonwHudFrame.hidesSideActions(context)) return const SizedBox.shrink();
    final rail = PlayerRailLayout.resolve(context, player, online: online);
    final padding = MediaQuery.paddingOf(context);
    final detailsRight = rail.right + rail.width + 8;
    final selected = player.participants
        .where((p) => p.id == selectedId)
        .firstOrNull;
    return Stack(
      children: [
        if (selected != null)
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('player-dismiss'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: onClose,
            ),
          ),
        if (_compact(context)) _playerButton(context) else _rail(context, rail),
        if (selected != null)
          Positioned(
            top: rail.panelTop,
            right: detailsRight,
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            width: math.max(
              0,
              math.min(
                380,
                MediaQuery.sizeOf(context).width -
                    detailsRight -
                    padding.left -
                    12,
              ),
            ),
            child: Align(
              alignment: Alignment.topRight,
              child: MapGamepadRegion(
                section: MapHudSection.rightPlayers,
                priority: MapGamepadPriority.popup,
                onCancel: onClose,
                scrollBeforeFocus: true,
                child: _PlayerDetails(
                  player: player,
                  participant: selected,
                  onClose: onClose,
                  onDiplomacy: onDiplomacy,
                ),
              ),
            ),
          ),
      ],
    );
  }

  bool _compact(BuildContext context) =>
      AonwHudFrame.reservesMenu(context) &&
      !online &&
      selectedId == null &&
      player.participants.isNotEmpty &&
      MediaQuery.sizeOf(context).width < 620;

  Widget _playerButton(BuildContext context) => Positioned(
    top: AonwHudSideMenuLayout.top(context),
    right: MediaQuery.paddingOf(context).right + AonwMapStyle.inset,
    bottom: MediaQuery.paddingOf(context).bottom + 112,
    width: AonwHudSideMenuLayout.extent,
    child: _CompactPlayerRail(
      key: ValueKey(player.actorPlayerId),
      player: player,
      onSelect: onSelect,
    ),
  );

  Widget _rail(BuildContext context, PlayerRailLayout rail) => Positioned(
    top: rail.top,
    right: rail.right,
    bottom: MediaQuery.paddingOf(context).bottom + 112,
    child: Align(
      alignment: Alignment.topRight,
      child: SizedBox(
        width: rail.width,
        child: PlayerRail(
          player: player,
          online: online,
          selectedId: selectedId,
          onSelect: onSelect,
        ),
      ),
    ),
  );
}

/// Keep the board clear until the player asks to see the roster.
final class _CompactPlayerRail extends StatefulWidget {
  const _CompactPlayerRail({
    required this.player,
    required this.onSelect,
    super.key,
  });

  final PlayerMapView player;
  final ValueChanged<String>? onSelect;

  @override
  State<_CompactPlayerRail> createState() => _CompactPlayerRailState();
}

final class _CompactPlayerRailState extends State<_CompactPlayerRail> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      MapGamepadRegion(
        section: MapHudSection.rightPlayers,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AonwMapStyle.surface,
            border: Border.all(color: AonwMapStyle.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Semantics(
            expanded: _expanded,
            child: AonwHudIconButton(
              key: const ValueKey('open-players'),
              tooltip: context.aonwL10n.playerText('title'),
              icon: const Icon(Icons.people_outline),
              mapIcon: AonwToolbarIconData.population,
              active: _expanded,
              onPressed: widget.onSelect == null
                  ? null
                  : () => setState(() => _expanded = !_expanded),
            ),
          ),
        ),
      ),
      if (_expanded)
        Flexible(
          child: PlayerRail(
            player: widget.player,
            selectedId: null,
            onSelect: widget.onSelect,
          ),
        ),
    ],
  );
}

final class _PlayerDetails extends StatelessWidget {
  const _PlayerDetails({
    required this.player,
    required this.participant,
    required this.onClose,
    this.onDiplomacy,
  });
  final PlayerMapView player;
  final MatchParticipantView participant;
  final VoidCallback onClose;
  final ValueChanged<String>? onDiplomacy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final own = participant.id == player.actorPlayerId;
    final relation = own ? null : player.diplomacy.relationWith(participant.id);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: AonwModalSurface(
          key: ValueKey('player-details-${participant.id}'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(l10n),
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.all(AonwSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AonwSpacing.md,
                    children: [
                      _line([
                        Text(
                          l10n.countryName(participant.country.name),
                          style: AonwTextStyles.bodyStrong,
                        ),
                        Text(
                          l10n.participantControlName(participant.kind.name),
                          style: AonwTextStyles.body,
                        ),
                      ]),
                      if (!own)
                        if (relation == null)
                          Text(
                            l10n.playerText('noContact'),
                            style: AonwTextStyles.body,
                          )
                        else ...[
                          _relation(l10n, relation),
                          if (onDiplomacy != null) _diplomacy(context),
                        ],
                      _turn(l10n, own),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AonwLocalizations l10n) => Container(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(232),
      border: Border(
        bottom: BorderSide(color: AonwColorTokens.copper.withAlpha(90)),
      ),
    ),
    child: Row(
      spacing: AonwSpacing.sm,
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            color: Color(participant.colorValue),
            shape: const CircleBorder(
              side: BorderSide(color: AonwColorTokens.brand),
            ),
          ),
          child: const SizedBox.square(dimension: 18),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Tooltip(
              message: participant.name,
              excludeFromSemantics: true,
              child: Text(
                participant.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AonwTextStyles.cardTitle,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('close-player-details'),
          autofocus: true,
          tooltip: l10n.resourceText('close'),
          onPressed: onClose,
          style: IconButton.styleFrom(backgroundColor: Colors.transparent),
          icon: const AonwToolbarIcon(
            AonwToolbarIconData.close,
            color: AonwColorTokens.textMuted,
            size: 20,
          ),
        ),
      ],
    ),
  );

  Widget _line(List<Widget> children) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    children: children,
  );

  Widget _relation(AonwLocalizations l10n, DiplomaticRelationView relation) {
    final color = playerRelationColor(relation.status);
    return _line([
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(36),
          border: Border.all(color: color.withAlpha(128)),
          borderRadius: BorderRadius.circular(AonwRadii.chip),
        ),
        child: Text(
          l10n.presentationName(relation.status.name),
          style: AonwTextStyles.bodyStrong,
        ),
      ),
      Text(
        l10n.diplomacyRelationScore(relation.relationScore),
        style: AonwTextStyles.body,
      ),
      if (relation.statusExpiresOnTurn case final expiry?)
        Text(l10n.diplomacyExpires(expiry), style: AonwTextStyles.bodySmall),
    ]);
  }

  Widget _diplomacy(BuildContext context) => AonwButton(
    key: const ValueKey('player-open-diplomacy'),
    label: context.aonwL10n.diplomacyText('open'),
    onPressed: () => onDiplomacy!(participant.id),
    icon: AonwToolbarIcon(
      AonwToolbarIconData.diplomacy,
      color: Theme.of(context).colorScheme.onPrimary,
      size: 18,
    ),
  );

  Widget _turn(AonwLocalizations l10n, bool own) {
    final turn = player.turnView;
    final required = turn.requiredSubmissionCount;
    final simultaneous = player.turnMode == MatchTurnModeView.simultaneous;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: AonwColorTokens.background.withAlpha(126),
        border: Border.all(color: AonwColorTokens.brand.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.sm,
        children: [
          _line([
            Text(
              l10n.multiplayerTurn(turn.number),
              style: AonwTextStyles.cardTitle,
            ),
            Text(
              l10n.turnModeName(player.turnMode.name),
              style: AonwTextStyles.bodySmall,
            ),
          ]),
          _status(l10n, own),
          if (simultaneous && !turn.outcome.isTerminal && required > 0) ...[
            Text(
              l10n.turnSummary(
                'progress',
                turn.number,
                turn.submittedCount,
                required,
              ),
              style: AonwTextStyles.bodyStrong,
            ),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: turn.submittedCount / required,
                color: AonwColorTokens.brand,
                backgroundColor: AonwColorTokens.chipSurface,
                borderRadius: BorderRadius.circular(AonwRadii.chip),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _status(AonwLocalizations l10n, bool own) => Row(
    spacing: AonwSpacing.sm,
    children: [
      if (!own && !player.turnView.outcome.isTerminal)
        const Icon(
          Icons.lock_outline_rounded,
          size: 14,
          color: AonwColorTokens.textSecondary,
        ),
      Expanded(
        child: Text(
          playerStatus(player, participant.id, l10n),
          style: AonwTextStyles.body,
        ),
      ),
    ],
  );
}
