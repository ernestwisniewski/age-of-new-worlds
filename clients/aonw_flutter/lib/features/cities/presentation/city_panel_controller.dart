import 'package:flutter/foundation.dart';

enum CityPanelView { summary, economy, structures, objectives, artifacts }

/// Controls which city detail is visible without changing the game state.
final class CityPanelController extends ValueNotifier<CityPanelView> {
  CityPanelController() : super(CityPanelView.summary);

  void open(CityPanelView view) => value = view;
}
