import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
// Reuse the installed FlutterFire test codec.
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
// ignore: depend_on_referenced_packages, implementation_imports
import 'package:firebase_database_platform_interface/src/pigeon/messages.pigeon.dart'
    as database_api;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quivro_mobile/core/local_writes.dart';
import 'package:quivro_mobile/core/profile_store.dart';
import 'package:quivro_mobile/core/settings.dart';
import 'package:quivro_mobile/core/theme.dart';
import 'package:quivro_mobile/screens/home_page.dart';
import 'package:quivro_mobile/widgets/home_coach_marks.dart';
import 'package:quivro_mobile/widgets/play_update_host.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messages = binding.defaultBinaryMessenger;
  const channel = MethodChannel('quivro/updates');
  const databaseEvents = MethodChannel('test/quivro/update-database-info');
  const observe = BasicMessageChannel<Object?>(
    'dev.flutter.pigeon.firebase_database_platform_interface.FirebaseDatabaseHostApi.queryObserve',
    database_api.FirebaseDatabaseHostApi.pigeonChannelCodec,
  );

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  testWidgets(
    'Play waits for home, news and coaching; animates and recovers safely',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        'quivro.nickname': 'Vedo',
        'quivro.avatar': 1,
        'quivro.lang': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      messages.setMockDecodedMessageHandler<Object?>(
        observe,
        (_) async => [databaseEvents.name],
      );
      messages.setMockMethodCallHandler(databaseEvents, (_) async => null);
      messages.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (_) async => ['wifi'],
      );
      messages.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (_) async => null,
      );
      addTearDown(() {
        messages.setMockDecodedMessageHandler<Object?>(observe, null);
        for (final name in [
          databaseEvents.name,
          'dev.fluttercommunity.plus/connectivity',
          'dev.fluttercommunity.plus/connectivity_status',
        ]) {
          messages.setMockMethodCallHandler(MethodChannel(name), null);
        }
      });
      final calls = <String>[];
      var status = 'available';
      var code = 20;
      var accepted = false;
      var failCheck = false;
      var failInstall = false;
      Completer<Map<String, Object?>>? delayedCheck;
      messages.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'check') {
          if (failCheck) throw PlatformException(code: 'offline');
          return delayedCheck?.future ??
              Future.value({
                'status': status,
                'versionCode': code,
                'downloaded': 0,
                'total': 0,
              });
        }
        if (call.method == 'start') return accepted;
        if (call.method == 'complete' && failInstall)
          throw PlatformException(code: 'install_failed');
        return null;
      });
      addTearDown(() => messages.setMockMethodCallHandler(channel, null));
      late GoRouter router;
      late SettingsController settings;
      var launched = false;
      var previewHome = false;
      var textScale = 1.0;
      var reduced = false;
      final renderSettings = ValueNotifier(0);
      addTearDown(renderSettings.dispose);

      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pump();
      }

      Future<void> entrance() async {
        await tester.pump(const Duration(seconds: 1));
        await settle();
        await settle();
      }

      Future<void> launch({bool tour = false, bool home = true}) async {
        if (launched) {
          await tester.pumpWidget(const SizedBox.shrink());
          router.dispose();
          settings.dispose();
        }
        launched = true;
        settings = SettingsController();
        await settings.load();
        final navigation = PlayUpdateNavigation();
        router = GoRouter(
          initialLocation: '/splash',
          observers: [navigation],
          routes: [
            GoRoute(
              path: '/splash',
              builder: (_, _) => const Scaffold(body: Text('Splash')),
            ),
            GoRoute(
              path: '/setup',
              builder: (_, _) => const Scaffold(body: Text('Profile')),
            ),
            GoRoute(
              path: '/room/:code',
              builder: (_, _) => const Scaffold(body: Text('Live quiz')),
            ),
            GoRoute(
              path: '/',
              builder: (_, _) => previewHome
                  ? Builder(
                      builder: (context) {
                        PlayUpdateHost.homeStatus(context, ready: true);
                        return const Scaffold(
                          body: Center(child: Text('Quivro')),
                        );
                      },
                    )
                  : HomePage(
                      profile: const PlayerProfile(nickname: 'Vedo', avatar: 1),
                      showCoachMarks: tour,
                    ),
            ),
          ],
        );
        await tester.pumpWidget(
          AnimatedBuilder(
            animation: Listenable.merge([settings, renderSettings]),
            builder: (context, _) => Settings(
              controller: settings,
              child: MaterialApp.router(
                theme: buildQuivroTheme(),
                darkTheme: buildQuivroDarkTheme(),
                themeMode: settings.themeMode,
                routerConfig: router,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(textScale),
                    disableAnimations: reduced,
                  ),
                  child: buildQuivroSystemBars(
                    context,
                    PlayUpdateHost(navigation: navigation, child: child!),
                  ),
                ),
              ),
            ),
          ),
        );
        await settle();
        if (home) {
          router.go('/');
          await entrance();
        }
      }

      Future<void> notify(
        String value, {
        int downloaded = 0,
        int total = 0,
      }) async {
        await messages.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('state', {
              'status': value,
              'versionCode': code,
              'downloaded': downloaded,
              'total': total,
            }),
          ),
          (_) {},
        );
        await tester.pump();
      }

      Future<void> resume() async {
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          binding.handleAppLifecycleStateChanged(state);
        }
        await settle();
      }

      final card = find.byKey(const ValueKey('play-update-card'));
      await launch(tour: true, home: false);
      await resume();
      expect(calls, isEmpty, reason: 'No updates during splash');
      router.go('/setup');
      await entrance();
      await resume();
      expect(calls, isEmpty, reason: 'No updates during profile setup');
      router.go('/');
      await entrance();
      expect(find.text('Cartoons are here').hitTestable(), findsOneWidget);
      expect(calls, isEmpty, reason: 'Unread news has priority');
      await tester.tap(find.text('×').hitTestable());
      await entrance();
      expect(find.byType(HomeCoachMarks), findsOneWidget);
      expect(calls, isEmpty, reason: 'First-run coaching has priority');
      await tester.tap(find.byKey(const ValueKey('home-coach-skip')));
      await entrance();
      expect(calls.where((call) => call == 'start'), hasLength(1));
      expect(prefs.getInt('playUpdatePromptAt.$code'), isNotNull);
      expect(card, findsNothing, reason: 'Declining Play consent is quiet');
      await resume();
      await launch();
      expect(
        calls.where((call) => call == 'start'),
        hasLength(1),
        reason: 'Cooldown survives launch and resume',
      );
      code++;
      await resume();
      expect(calls.where((call) => call == 'start'), hasLength(2));
      accepted = true;
      await prefs.setInt('playUpdatePromptAt.$code', 0);
      await resume();
      expect(find.text('Downloading update…'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      await notify('downloading', downloaded: 50, total: 100);
      await settle();
      expect(find.textContaining('%'), findsNothing);
      TextStyle renderedStyle(String text) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(
        renderedStyle('Downloading update\u2026').decoration,
        TextDecoration.none,
      );
      expect(renderedStyle('Downloading update\u2026').inherit, isFalse);
      final progressState = tester.state(
        find.byKey(const ValueKey('play-update-progress')),
      );
      final compact = tester.getRect(card);
      await notify('downloaded');
      await tester.pump(const Duration(milliseconds: 100));
      final middle = tester.getRect(card);
      final actions = find.byKey(const ValueKey('play-update-actions'));
      expect(
        tester
            .widget<Opacity>(
              find
                  .descendant(of: actions, matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        inExclusiveRange(0, 1),
      );
      await settle();
      expect(
        middle.height,
        inExclusiveRange(compact.height, tester.getRect(card).height),
      );
      expect(middle.bottom, compact.bottom);
      expect(
        tester.state(find.byKey(const ValueKey('play-update-progress'))),
        same(progressState),
      );
      expect(find.textContaining('%'), findsNothing);
      expect(
        renderedStyle('Later').fontFamily,
        renderedStyle('Restart').fontFamily,
      );
      expect(
        renderedStyle('Later').fontSize,
        renderedStyle('Restart').fontSize,
      );
      expect(
        renderedStyle('Later').fontWeight,
        renderedStyle('Restart').fontWeight,
      );
      code++;
      await notify('downloading', downloaded: 50, total: 100);
      await settle();
      await tester.tap(find.byTooltip('Hide update'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final outgoing = tester.widget<FadeTransition>(
        find.ancestor(of: card, matching: find.byType(FadeTransition)).first,
      );
      expect(outgoing.opacity.value, inExclusiveRange(0, 1));
      await settle();
      expect(card, findsNothing);
      await notify('downloading', downloaded: 60, total: 100);
      await settle();
      expect(card, findsNothing);
      await notify('downloaded');
      await tester.pump(const Duration(milliseconds: 140));
      final incoming = tester.widget<FadeTransition>(
        find.ancestor(of: card, matching: find.byType(FadeTransition)).first,
      );
      expect(incoming.opacity.value, inExclusiveRange(0, 1));
      await settle();
      expect(find.text('Update ready'), findsOneWidget);

      router.go('/room/ABC123');
      await entrance();
      final before = calls.length;
      await resume();
      await notify('downloaded');
      await settle();
      expect(calls.length, before, reason: 'No consent during a live quiz');
      expect(card, findsNothing);
      status = 'downloaded';
      router.go('/');
      await entrance();
      expect(card, findsOneWidget);
      final homeContext = tester.element(find.byType(HomePage));
      unawaited(
        showDialog<void>(
          context: homeContext,
          builder: (_) => const AlertDialog(title: Text('Modal')),
        ),
      );
      await settle();
      await settle();
      expect(card, findsNothing);
      Navigator.of(homeContext).pop();
      await entrance();
      expect(card, findsOneWidget);
      delayedCheck = Completer();
      await resume();
      await notify('downloaded');
      delayedCheck.complete({'status': 'available', 'versionCode': code});
      delayedCheck = null;
      await notify('downloading', downloaded: 99, total: 100);
      await settle();
      expect(
        find.text('Update ready'),
        findsOneWidget,
        reason: 'Ignore stale checks and late progress',
      );

      final pendingSave = Completer<bool>();
      final save = LocalWrites.run('update-test', () => pendingSave.future);
      final completions = calls.where((call) => call == 'complete').length;
      failInstall = true;
      await tester.tap(find.text('Restart'));
      await settle();
      expect(calls.where((call) => call == 'complete'), hasLength(completions));
      pendingSave.complete(true);
      await save;
      await settle();
      expect(find.text('Could not install update'), findsOneWidget);
      failInstall = false;
      var saveFails = true;
      await expectLater(
        LocalWrites.run('update-test', () async => !saveFails),
        throwsStateError,
      );
      await tester.tap(find.text('Restart'));
      await settle();
      expect(find.text('Could not save your settings'), findsOneWidget);
      saveFails = false;
      await tester.tap(find.text('Try again'));
      await settle();
      expect(find.text('Installing update…'), findsOneWidget);
      await notify('failed');
      await settle();
      expect(find.text('Could not install update'), findsOneWidget);

      await settings.setLanguage(AppLanguage.bs);
      await notify('downloaded');
      await settle();
      // Test large-text card layout independently of the existing join form.
      router.go('/setup');
      await entrance();
      previewHome = true;
      router.go('/');
      await entrance();
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await settings.setThemeMode(mode);
        for (final size in [const Size(320, 640), const Size(640, 320)]) {
          tester.view.physicalSize = size;
          textScale = 1.8;
          reduced = true;
          renderSettings.value++;
          await entrance();
          expect(tester.takeException(), isNull, reason: '$mode at $size');
          await tester.ensureVisible(find.text('Kasnije'));
          await settle();
          expect(find.text('Kasnije').hitTestable(), findsOneWidget);
        }
      }
      await tester.tap(find.text('Kasnije'));
      await settle();
      expect(card, findsNothing);
      await resume();
      expect(card, findsNothing, reason: 'Later survives resume');
      tester.view.physicalSize = const Size(390, 844);
      textScale = 1;
      reduced = false;
      status = 'failed';
      await launch();
      await entrance();
      expect(find.text('Preuzimanje je prekinuto'), findsOneWidget);
      await tester.ensureVisible(find.text('Pokušaj ponovo'));
      await settle();
      await tester.tap(find.text('Pokušaj ponovo'));
      await settle();
      expect(calls.last, 'start', reason: 'Explicit retry bypasses cooldown');
      failCheck = true;
      await launch();
      expect(card, findsNothing);
      expect(tester.takeException(), isNull);
      calls.clear();
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await launch();
      expect(calls, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      settings.dispose();
    },
  );
}
