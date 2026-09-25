import 'dart:async';
import 'dart:convert';

import 'package:aonw_flutter/features/multiplayer/application/match_history_port.dart';
import 'package:aonw_flutter/features/multiplayer/application/online_archive_port.dart';
import 'package:aonw_flutter/features/multiplayer/infrastructure/online_reference_envelope.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_transfer.dart';
import 'package:aonw_flutter/features/save_game/application/online_save_transfer_workflow.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../multiplayer/presentation/match_history_fixture.dart';

void main() {
  test('reference envelope remains bound to the configured origin', () {
    final encoded = OnlineReferenceEnvelope.wrap(
      origin: 'https://game.test/',
      document: '{"matchId":"one"}',
    );
    expect(
      OnlineReferenceEnvelope.unwrap(
        origin: 'https://game.test/',
        document: encoded,
      ),
      '{"matchId":"one"}',
    );
    for (final changes in <Map<String, Object?>>[
      {'origin': 'https://other.test/'},
      {'version': 2},
      {'token': 'secret'},
      {'reference': <String, Object?>{}},
      {'reference': 'x' * 4097},
    ]) {
      expect(
        () => OnlineReferenceEnvelope.unwrap(
          origin: 'https://game.test/',
          document: jsonEncode({
            ...jsonDecode(encoded) as Map<String, Object?>,
            ...changes,
          }),
        ),
        throwsFormatException,
      );
    }
    expect(
      () => OnlineReferenceEnvelope.wrap(
        origin: 'https://game.test/',
        document: 'x' * 4097,
      ),
      throwsFormatException,
    );
  });

  test('local documents remain owned by the local import path', () async {
    final archive = _Archive();
    final flow = OnlineSaveTransferWorkflow(
      archive: archive,
      transfer: _Transfer(),
    );
    expect(await flow.importReference('{"schemaVersion":3}'), isNull);
    expect(await flow.importReference('{'), isNull);
    expect(archive.inspected, isEmpty);
  });

  test(
    'import returns authorized archive metadata without saving game state',
    () async {
      final archive = _Archive();
      final transfer = _Transfer();
      final flow = OnlineSaveTransferWorkflow(
        archive: archive,
        transfer: transfer,
      );
      final result = (await flow.importReference(_reference))!;
      expect(result.completed, isTrue);
      expect(result.onlineAccountId, 'account');
      expect(result.onlineEntry!.match.matchId, 'match-first');
      expect(result.scenario, isNull);
      expect(archive.inspected, [_reference]);
      expect(transfer.documents, isEmpty);
    },
  );

  test(
    'signed-out and changed accounts cannot complete import or export',
    () async {
      final archive = _Archive()..archiveAccountId = null;
      final transfer = _Transfer();
      final flow = OnlineSaveTransferWorkflow(
        archive: archive,
        transfer: transfer,
      );
      expect(
        (await flow.importReference(_reference))!.failure,
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
      expect(
        (await flow.exportReference('match-first')).failure,
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
      archive.archiveAccountId = 'account';
      archive.pending = Completer<MatchHistoryEntryView>();
      final importing = flow.importReference(_reference);
      archive.archiveAccountId = 'other';
      archive.pending!.complete(historyPage().entries.first);
      expect(
        (await importing)!.failure,
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
      archive.exportPending = Completer<String>();
      final exporting = flow.exportReference('match-first');
      archive.archiveAccountId = null;
      archive.exportPending!.complete(_reference);
      expect(
        (await exporting).failure,
        LocalSaveTransferFailureViewCode.authenticationRequired,
      );
      expect(transfer.documents, isEmpty);
    },
  );

  test(
    'export uses the platform port, cancellation and transfer failures',
    () async {
      final archive = _Archive();
      final transfer = _Transfer();
      final flow = OnlineSaveTransferWorkflow(
        archive: archive,
        transfer: transfer,
      );
      expect((await flow.exportReference('match-first')).completed, isTrue);
      expect(archive.exported, ['match-first']);
      expect(transfer.documents, [_reference]);
      expect(transfer.names.single, 'aonw-online-match-first.aonwsave');
      transfer.disposition = LocalSaveExportDisposition.cancelled;
      expect(
        (await flow.exportReference('match-first')).status,
        LocalSaveTransferStatusView.cancelled,
      );
      transfer.failure = StateError('filesystem');
      expect(
        (await flow.exportReference('match-first')).failure,
        LocalSaveTransferFailureViewCode.exportFailed,
      );
    },
  );
}

const _reference = '{"format":"aonw.online-reference.bundle"}';

final class _Archive implements OnlineArchivePort {
  @override
  String? archiveAccountId = 'account';
  final inspected = <String>[];
  final exported = <String>[];
  Completer<MatchHistoryEntryView>? pending;
  Completer<String>? exportPending;
  @override
  Future<MatchHistoryEntryView> inspectReference(String document) async {
    inspected.add(document);
    return pending?.future ?? historyPage().entries.first;
  }

  @override
  Future<String> exportReference(String matchId) async {
    exported.add(matchId);
    return exportPending?.future ?? _reference;
  }

  @override
  Future<MatchHistoryEntryView> readArchive(String matchId) async =>
      historyPage().entries.first;
}

final class _Transfer implements LocalSaveTransferPort {
  final documents = <String>[];
  final names = <String>[];
  Object? failure;
  var disposition = LocalSaveExportDisposition.completed;
  @override
  Future<LocalSavePickedDocumentView?> pickSaveDocument() async => null;
  @override
  Future<LocalSaveExportDisposition> exportSaveDocument({
    required String suggestedName,
    required String document,
  }) async {
    if (failure case final error?) throw error;
    documents.add(document);
    names.add(suggestedName);
    return disposition;
  }
}
