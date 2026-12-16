import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/notice_composition.dart';
import 'core/notice_theme.dart';
import 'features/notices/presentation/notices_screen.dart';

const noticeLocales = [Locale('en'), Locale('bn')];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: noticeOverrides(),
      retry: (_, _) => null,
      child: EasyLocalization(
        supportedLocales: noticeLocales,
        fallbackLocale: noticeLocales.first,
        path: 'assets/translations',
        child: const NoticeApp(),
      ),
    ),
  );
}

class NoticeApp extends StatefulWidget {
  const NoticeApp({super.key});

  @override
  State<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends State<NoticeApp> {
  final _router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const NoticesScreen())],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr('app_title'),
      routerConfig: _router,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      theme: noticeTheme(Brightness.light),
      darkTheme: noticeTheme(Brightness.dark),
    );
  }
}
