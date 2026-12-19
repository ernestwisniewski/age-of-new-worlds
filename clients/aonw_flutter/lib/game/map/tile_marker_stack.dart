import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/read_model/map_view.dart';

/// Objectives, artifacts and cities share the board's depth order. Units
/// remain in their own layer above every tile, including during movement.
final class TileMarkerStack extends Component {
  TileMarkerStack(List<TileMarkerLayer> layers)
    : super(priority: 45, children: layers);

  List<Component>? _ordered;

  @override
  void onChildrenChanged(Component child, ChildrenChangeType type) {
    super.onChildrenChanged(child, type);
    _ordered = null;
  }

  List<Component> _order() {
    final markers = [for (final layer in children) ...layer.children];
    mergeSort(markers, compare: (a, b) => a.priority.compareTo(b.priority));
    return markers;
  }

  @override
  void renderTree(ui.Canvas canvas) {
    // Layer components only manage lifecycle. Paint each marker once, keeping
    // the layer's visibility and the marker's own transforms and culling.
    for (final marker in _ordered ??= _order()) {
      if (marker.parent case TileMarkerLayer(isVisible: true)) {
        renderChild(canvas, marker);
      }
    }
  }
}

abstract base class TileMarkerLayer extends Component with HasVisibility {
  TileMarkerLayer({required int depth}) : super(priority: depth) {
    isVisible = false;
  }

  // The archived renderer uses a common row stride and offsets the column
  // by marker kind. This matters when markers overlap at strategic zoom.
  void placeOnTile(Component marker, MapHexCoordinate hex) {
    final order = hex.row * 1000 + hex.col + priority;
    if (marker.priority == order) return;
    marker.priority = order;
    _invalidateOrder();
  }

  @override
  void onChildrenChanged(Component child, ChildrenChangeType type) {
    super.onChildrenChanged(child, type);
    _invalidateOrder();
  }

  void _invalidateOrder() {
    final stack = parent;
    if (stack is TileMarkerStack) stack._ordered = null;
  }
}
