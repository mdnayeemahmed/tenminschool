import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../features/notices/data/mock_notice_api.dart';
import '../features/notices/data/notice_repository_impl.dart';
import '../features/notices/notice_providers.dart';

List<Override> noticeOverrides() {
  final storage = SharedPreferencesAsync();
  final connectivity = Connectivity();
  const storageKey = 'notice101.read_ids.v1';
  final mockApi = MockNoticeApi(
    loadAsset: () => rootBundle.loadString('assets/mock/notices.json'),
    isOnline: () async {
      final results = await connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    },
    readIds: () async => await storage.getStringList(storageKey) ?? [],
    writeIds: (ids) => storage.setStringList(storageKey, ids),
  );

  return [
    noticeRepositoryProvider.overrideWith((ref) {
      final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'));
      dio.httpClientAdapter = mockApi;
      ref.onDispose(() => dio.close(force: true));
      return NoticeRepositoryImpl(dio);
    }),
    if (kDebugMode)
      noticeDemoControlsProvider.overrideWithValue(_MockDemoControls(mockApi)),
  ];
}

final class _MockDemoControls implements NoticeDemoControls {
  _MockDemoControls(this._api);

  final MockNoticeApi _api;

  @override
  void armLoadFailure() => _api.failNextLoad = true;

  @override
  void armSaveFailure() => _api.failNextSave = true;

  @override
  void setEmpty(bool value) => _api.showEmpty = value;
}
