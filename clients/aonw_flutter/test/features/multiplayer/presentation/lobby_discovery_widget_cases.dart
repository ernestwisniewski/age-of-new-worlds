part of 'multiplayer_screen_test.dart';

void lobbyDiscoveryWidgetCases() {
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [const Size(390, 640), const Size(844, 390)]) {
      testWidgets('all lobby entries remain usable at 200% $language $size', (
        tester,
      ) async {
        String? copiedCode;
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copiedCode = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final session = _DiscoverySession();
        final controller = MultiplayerController(
          MultiplayerCoordinator(session: session, documents: _Documents()),
        );
        addTearDown(controller.dispose);
        await controller.initialize();
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(language),
            theme: AonwTheme.dark,
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(2),
              ),
              child: MultiplayerScreen(controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final mode in ['privateHost', 'publicHost', 'quickplay']) {
          await _selectLobbyEntry(tester, mode);
          await _reachLobbyAction(tester, 'multiplayer-create-match');
          _expectLobbyTextReadable(tester);
          expect(tester.takeException(), isNull);
        }
        await _selectLobbyEntry(tester, 'publicBrowse');
        expect(session.publicReads, 1);
        final seat = find.byKey(
          const ValueKey(('multiplayer-public-seat', 'match-1', 'player-2')),
        );
        await tester.ensureVisible(seat);
        await tester.pumpAndSettle();
        expect(seat.hitTestable(), findsOneWidget);
        _expectLobbyTextReadable(tester);
        await _selectLobbyEntry(tester, 'privateJoin');
        await _reachLobbyAction(tester, 'multiplayer-invitation-code');
        await tester.enterText(
          find.byKey(const ValueKey('multiplayer-invitation-code')),
          ' invite-code ',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(session.invitationUsed, 'invite-code');
        await _reachLobbyAction(tester, 'multiplayer-copy-invitation');
        await tester.tap(
          find.byKey(const ValueKey('multiplayer-copy-invitation')),
        );
        await tester.pumpAndSettle();
        expect(copiedCode, 'invite-code');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'public seat and quickplay actions forward only the selected intent',
    (tester) async {
      final session = _DiscoverySession();
      final controller = MultiplayerController(
        MultiplayerCoordinator(session: session, documents: _Documents()),
      );
      addTearDown(controller.dispose);
      await controller.initialize();
      await tester.pumpWidget(
        LocalizedTestApp(home: MultiplayerScreen(controller: controller)),
      );
      await tester.pumpAndSettle();
      await _selectLobbyEntry(tester, 'publicBrowse');
      final seat = find.byKey(
        const ValueKey(('multiplayer-public-seat', 'match-1', 'player-2')),
      );
      await tester.ensureVisible(seat);
      await tester.pumpAndSettle();
      await tester.tap(seat);
      await tester.pumpAndSettle();
      expect(session.seatUsed, 'player-2');
      await controller.closeWaitingRoom();
      await tester.pumpAndSettle();
      await _selectLobbyEntry(tester, 'quickplay');
      await _reachLobbyAction(tester, 'multiplayer-create-match');
      await tester.tap(find.byKey(const ValueKey('multiplayer-create-match')));
      await tester.pumpAndSettle();
      expect(session.quickplayCalls, 1);
      expect(find.byKey(const ValueKey('multiplayer-ready')), findsNothing);
      expect(
        find.byKey(const ValueKey('multiplayer-start-match')),
        findsNothing,
      );
      await _reachLobbyAction(tester, 'multiplayer-leave-lobby');
      final reads = session.publicReads;
      await tester.pump(const Duration(seconds: 10));
      expect(session.publicReads, reads);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
