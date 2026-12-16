import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tenminschool/features/notices/data/mock_notice_api.dart';
import 'package:tenminschool/features/notices/data/notice_repository_impl.dart';
import 'package:tenminschool/features/notices/notice_providers.dart';
import 'package:tenminschool/main.dart';

const _frame = Key('phone-viewport');
const _capturePath = String.fromEnvironment('NOTICE_CAPTURE_PATH');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mockJson = File('assets/mock/notices.json').readAsStringSync();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('shows skeleton for five seconds, then expands and marks read', (
    tester,
  ) async {
    final h = await _mount(tester, mockJson);
    expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
    await _capture(tester, '01-loading');
    await tester.pump(const Duration(seconds: 4));
    expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 999));
    expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(_semanticsLabel('7 unread'), findsOneWidget);
    expect(find.text('Exam routine published'), findsOneWidget);
    await _capture(tester, '02-notices');
    await tester.tap(find.text('Exam routine published'));
    await tester.tap(find.text('Exam routine published'));
    await tester.pump();
    expect(_semanticsLabel('6 unread'), findsOneWidget);
    expect(
      find.text(
        "The exam routine is now available. Check the date and time for each subject before your first paper.",
      ),
      findsOneWidget,
    );
    expect(h.savedIds, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(h.savedIds, contains('n_006'));
    await _capture(tester, '03-notice-opened');

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsNothing);
    expect(find.text('New live class added'), findsOneWidget);
  });

  testWidgets('filters Exams and Classes without changing the unread count', (
    tester,
  ) async {
    await _mount(tester, mockJson);
    await _finishLoad(tester);

    await tester.tap(find.widgetWithText(InkWell, 'Exams').first);
    await tester.pumpAndSettle();
    expect(find.text('Exam routine published'), findsOneWidget);
    expect(find.text('New live class added'), findsNothing);
    expect(_semanticsLabel('7 unread'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'Classes').first);
    await tester.pumpAndSettle();
    expect(find.text('New live class added'), findsOneWidget);
    expect(find.text('Exam routine published'), findsNothing);
  });

  testWidgets('rolls back a single save and retries through the snackbar', (
    tester,
  ) async {
    final h = await _mount(tester, mockJson);
    await _finishLoad(tester);
    h.api.failNextSave = true;
    await tester.tap(find.text('Exam routine published'));
    await tester.pump();
    expect(_semanticsLabel('6 unread'), findsOneWidget);

    await tester.tap(find.text('New live class added'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(_semanticsLabel('7 unread'), findsOneWidget);
    expect(
      find.text(
        "The exam routine is now available. Check the date and time for each subject before your first paper.",
      ),
      findsNothing,
    );
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(h.savedIds, isEmpty);
    await _capture(tester, '04-save-rollback');

    await tester.tap(find.text('RETRY'));
    await tester.pump();
    expect(_semanticsLabel('6 unread'), findsOneWidget);
    expect(
      find.text(
        'The exam routine is now available. Check the date and time for each subject before your first paper.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(h.savedIds, contains('n_006'));
    expect(h.savedIds, isNot(contains('n_007')));
  });

  testWidgets('rolls back mark all, retries, and shows the caught-up filter', (
    tester,
  ) async {
    final h = await _mount(tester, mockJson);
    await _finishLoad(tester);
    h.api.failNextSave = true;

    await tester.tap(find.text('Mark all read'));
    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    expect(_semanticsLabel('0 unread'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(_semanticsLabel('7 unread'), findsOneWidget);
    expect(find.text("Couldn't mark all notices as read"), findsOneWidget);

    await tester.tap(find.text('RETRY'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(h.savedIds, hasLength(12));
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
    await _capture(tester, '07-unread-empty');
  });

  testWidgets('shows empty and recovers from offline using Retry', (
    tester,
  ) async {
    final h = await _mount(tester, mockJson, empty: true);
    await _finishLoad(tester);
    expect(find.text('No notices yet'), findsOneWidget);
    await _capture(tester, '05-empty');

    h.api.showEmpty = false;
    h.online = false;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 450));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _finishLoad(tester);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    await _capture(tester, '06-load-error');

    h.online = true;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
    await _finishLoad(tester);
    expect(_semanticsLabel('7 unread'), findsOneWidget);
  });

  testWidgets('renders Bangla in dark mode', (tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );
    await _mount(tester, mockJson, locale: const Locale('bn'));
    await _finishLoad(tester);
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('পরীক্ষার সময়সূচি প্রকাশিত'), findsOneWidget);
    expect(_semanticsLabel('৭টি অপঠিত'), findsOneWidget);
    await _capture(tester, '08-bangla-dark');
  });

  test('mock API persists across a new instance and filters on GET', () async {
    var stored = <String>[];
    MockNoticeApi newApi() => MockNoticeApi(
      loadAsset: () async => mockJson,
      isOnline: () async => true,
      readIds: () async => stored,
      writeIds: (ids) async => stored = ids,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );

    final firstDio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'))
      ..httpClientAdapter = newApi();
    final first = NoticeRepositoryImpl(firstDio);
    expect(await first.fetch(), hasLength(12));
    await first.markRead('n_006');
    firstDio.close();

    final restartedDio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'))
      ..httpClientAdapter = newApi();
    final restarted = NoticeRepositoryImpl(restartedDio);
    expect((await restarted.fetch()).first.isRead, isTrue);
    expect(await restarted.fetch(unreadOnly: true), hasLength(6));
    restartedDio.close();
  });
}

Finder _semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

Future<_Harness> _mount(
  WidgetTester tester,
  String mockJson, {
  bool empty = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final harness = _Harness(mockJson);
  harness.api.showEmpty = empty;
  final translations = {
    for (final code in ['en', 'bn'])
      code:
          jsonDecode(File('assets/translations/$code.json').readAsStringSync())
              as Map<String, dynamic>,
  };

  await tester.pumpWidget(
    RepaintBoundary(
      key: _frame,
      child: ProviderScope(
        retry: (_, _) => null,
        overrides: [
          noticeRepositoryProvider.overrideWithValue(harness.repository),
        ],
        child: EasyLocalization(
          supportedLocales: noticeLocales,
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          startLocale: locale,
          saveLocale: false,
          assetLoader: _Translations(translations),
          child: const NoticeApp(),
        ),
      ),
    ),
  );
  await tester.pump();
  return harness;
}

Future<void> _finishLoad(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  if (_capturePath.isEmpty) return;
  await tester.runAsync(() async {
    final widget = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_frame),
    );
    final image = await widget.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final folder = Directory(_capturePath)..createSync(recursive: true);
    File(
      '${folder.path}/$name.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

class _Translations extends AssetLoader {
  const _Translations(this.translations);

  final Map<String, Map<String, dynamic>> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      translations[locale.languageCode];
}

class _Harness {
  _Harness(String mockJson) {
    api = MockNoticeApi(
      loadAsset: () async => mockJson,
      isOnline: () async => online,
      readIds: () async => savedIds,
      writeIds: (ids) async => savedIds = ids,
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'))
      ..httpClientAdapter = api;
    repository = NoticeRepositoryImpl(dio);
  }

  bool online = true;
  List<String> savedIds = [];
  late final MockNoticeApi api;
  late final NoticeRepositoryImpl repository;
}
