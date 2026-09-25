import 'dart:convert';

import '../../multiplayer/application/online_archive_port.dart';
import 'local_save_transfer.dart';

final class OnlineSaveTransferWorkflow {
  const OnlineSaveTransferWorkflow({
    required this.archive,
    required this.transfer,
  });

  final OnlineArchivePort archive;
  final LocalSaveTransferPort transfer;

  Future<LocalSaveTransferResultView?> importReference(String document) async {
    Object? value;
    try {
      value = jsonDecode(document);
    } on FormatException {
      return null; // The local engine reports invalid local save documents.
    }
    if (value is! Map<String, Object?> ||
        value['format'] != 'aonw.online-reference.bundle') {
      return null;
    }
    final account = archive.archiveAccountId;
    if (account == null) {
      return const LocalSaveTransferResultView.failed(
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
    }
    try {
      final entry = await archive.inspectReference(document);
      if (archive.archiveAccountId != account) {
        return const LocalSaveTransferResultView.failed(
          LocalSaveTransferFailureViewCode.authenticationRequired,
        );
      }
      return LocalSaveTransferResultView.online(
        accountId: account,
        entry: entry,
      );
    } on Object {
      return const LocalSaveTransferResultView.failed(
        LocalSaveTransferFailureViewCode.incompatible,
      );
    }
  }

  Future<LocalSaveTransferResultView> exportReference(String matchId) async {
    final account = archive.archiveAccountId;
    if (account == null) {
      return const LocalSaveTransferResultView.failed(
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
    }
    try {
      final document = await archive.exportReference(matchId);
      if (archive.archiveAccountId != account) {
        return const LocalSaveTransferResultView.failed(
          LocalSaveTransferFailureViewCode.authenticationRequired,
        );
      }
      final disposition = await transfer.exportSaveDocument(
        suggestedName:
            'aonw-online-${matchId.replaceAll(RegExp(r"[^A-Za-z0-9-]"), "")}.aonwsave',
        document: document,
      );
      return disposition == LocalSaveExportDisposition.cancelled
          ? const LocalSaveTransferResultView.cancelled()
          : const LocalSaveTransferResultView.completed(scenario: null);
    } on Object {
      return const LocalSaveTransferResultView.failed(
        LocalSaveTransferFailureViewCode.exportFailed,
      );
    }
  }
}
