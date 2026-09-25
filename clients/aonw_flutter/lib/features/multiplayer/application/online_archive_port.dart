import 'match_history_port.dart';

/// Authorized metadata and portable server locators, without canonical saves.
abstract interface class OnlineArchivePort {
  String? get archiveAccountId;
  Future<MatchHistoryEntryView> readArchive(String matchId);
  Future<String> exportReference(String matchId);
  Future<MatchHistoryEntryView> inspectReference(String document);
}
