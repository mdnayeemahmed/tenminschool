import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/notice_repository.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  throw StateError('NoticeRepository must be provided at startup');
});

/// A presentation-friendly capability for demonstrating mock state transitions.
abstract interface class NoticeDemoControls {
  void armLoadFailure();
  void armSaveFailure();
  void setEmpty(bool value);
}

final noticeDemoControlsProvider = Provider<NoticeDemoControls?>((ref) => null);
