import 'package:flutter/material.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/combat_preview_identity.dart';
import '../application/combat_state.dart';
import '../read_model/combat_view.dart';
import 'combat_preview_dialog.dart';

part 'combat_preview_modal_host_state.dart';

/// A preview is shown only while its disclosed target and full stamp match.
final class CombatPreviewModalHost extends StatefulWidget {
  const CombatPreviewModalHost({
    required this.state,
    required this.player,
    required this.enabled,
    required this.canCancel,
    required this.onConfirm,
    required this.onCancel,
    required this.onCityConquestAction,
    required this.child,
    this.map,
    super.key,
  });

  final CombatState? state;
  final PlayerMapView player;
  final MapView? map;
  final bool enabled;
  final bool canCancel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final Widget child;

  @override
  State<CombatPreviewModalHost> createState() => _CombatPreviewModalHostState();
}
