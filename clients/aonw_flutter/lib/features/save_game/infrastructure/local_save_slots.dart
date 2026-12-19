import 'dart:convert';
import 'dart:math';

import '../../local_game/application/local_game_catalog.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/local_save_store.dart';

const _slotPrefix = 'save-';

String manualSaveId(LocalGameScenarioView scenario, String suffix) =>
    '$_slotPrefix${scenario.name}-$suffix';

String automaticSaveId(
  LocalGameScenarioView scenario,
  bool privateHandoff,
  MatchTurnModeView turnMode,
) =>
    'auto-${scenario.name}-${privateHandoff ? 'hotseat' : 'single'}-${turnMode.name}';

LocalSaveSlotView? _automaticSlot(String name) {
  final parts = name.split('-');
  if (parts.length != 4 || parts[0] != 'auto') return null;
  final scenario = LocalGameScenarioView.values
      .where((value) => value.name == parts[1])
      .firstOrNull;
  if (scenario == null ||
      !['single', 'hotseat'].contains(parts[2]) ||
      !MatchTurnModeView.values.any((value) => value.name == parts[3])) {
    return null;
  }
  return LocalSaveSlotView(
    id: name,
    scenario: scenario,
    automatic: true,
    savedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
}

LocalSaveSlotView? saveSlotFromId(String name) {
  if (!name.startsWith(_slotPrefix)) return _automaticSlot(name);
  for (final scenario in LocalGameScenarioView.values) {
    final prefix = '$_slotPrefix${scenario.name}-';
    if (!name.startsWith(prefix)) continue;
    final suffix = name.substring(prefix.length);
    if (RegExp(r'^[a-f0-9]{16,64}$').hasMatch(suffix)) {
      return LocalSaveSlotView(
        id: name,
        scenario: scenario,
        savedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
    }
  }
  return null;
}

void validateSaveSlot(LocalSaveSlotView slot) {
  final inferred = saveSlotFromId(slot.id);
  if (inferred == null ||
      inferred.scenario != slot.scenario ||
      inferred.automatic != slot.automatic) {
    throw ArgumentError.value(slot.id, 'slot.id', 'invalid local save slot');
  }
}

String? normalizeSaveName(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) return null;
  return normalized.length <= 80 ? normalized : normalized.substring(0, 80);
}

void validateSaveDocument(String document) {
  final length = utf8.encode(document).length;
  if (length <= 0 || length > maxLocalSaveDocumentBytes) {
    throw LocalSaveStoreException(
      code: 'save_size_invalid',
      message: 'The save document has an invalid byte length.',
      diagnosticCause: StateError('Save document byte length: $length'),
      diagnosticStackTrace: StackTrace.current,
    );
  }
}

String newSaveSuffix() {
  final random = Random.secure();
  return [
    for (var index = 0; index < 16; index += 1)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
