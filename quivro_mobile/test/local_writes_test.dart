import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quivro_mobile/core/local_writes.dart';
import 'package:quivro_mobile/core/profile_store.dart';
import 'package:quivro_mobile/core/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Restart drains ordered profile/preferences writes and retries failures',
    () async {
      SharedPreferences.setMockInitialValues({});
      final pending = Completer<bool>();
      final write = LocalWrites.run('delayed', () => pending.future);
      var flushed = false;
      final flush = LocalWrites.flush().then((_) => flushed = true);
      await Future<void>.delayed(Duration.zero);
      expect(flushed, isFalse);
      pending.complete(true);
      await write;
      await flush;
      var fail = true;
      await expectLater(
        LocalWrites.run('retry', () async => !fail),
        throwsStateError,
      );
      await expectLater(LocalWrites.flush(), throwsStateError);
      fail = false;
      await LocalWrites.flush();
      // A successful newer snapshot supersedes the older failed snapshot.
      await expectLater(
        LocalWrites.run('profile', () async => false),
        throwsStateError,
      );
      await LocalWrites.run('profile', () async => true);
      await LocalWrites.flush();
      final store = ProfileStore();
      final settings = SettingsController();
      addTearDown(settings.dispose);
      unawaited(store.save(const PlayerProfile(nickname: 'Player', avatar: 2)));
      unawaited(store.saveActiveSession(code: 'ABC123', playerId: 'player'));
      unawaited(store.clearActiveSession());
      unawaited(settings.setLanguage(AppLanguage.bs));
      unawaited(settings.setHostBannerExpanded(false));
      await LocalWrites.flush();
      expect(await store.loadActiveSession(), isNull);
      expect(
        await store.load(),
        const PlayerProfile(nickname: 'Player', avatar: 2),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('quivro.lang'), 'bs');
      expect(prefs.getBool('quivro.hostBannerExpanded'), isFalse);
    },
  );

  for (var launch = 0; launch < 2; launch++) {
    testWidgets('The idle save queue works in another app lifecycle $launch', (
      tester,
    ) async {
      var done = false;
      final write = LocalWrites.run(
        'lifecycle',
        () async => true,
      ).then((_) => done = true);
      await tester.pump();
      await write;
      expect(done, isTrue);
    });
  }
}
