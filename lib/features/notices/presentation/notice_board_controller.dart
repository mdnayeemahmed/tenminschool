import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../notice_providers.dart';
import '../domain/notice_repository.dart';

part 'notice_board_controller.freezed.dart';
part 'notice_board_controller.g.dart';

@freezed
abstract class NoticeBoardState with _$NoticeBoardState {
  const NoticeBoardState._();

  const factory NoticeBoardState({
    required List<Notice> notices,
    String? expandedId,
    @Default(false) bool saving,
  }) = _NoticeBoardState;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;
}

@riverpod
class NoticeBoardController extends _$NoticeBoardController {
  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticeBoardState> build() async {
    final notices = await ref.watch(noticeRepositoryProvider).fetch();
    return NoticeBoardState(notices: notices);
  }

  Future<void> reload() async {
    if (state.isLoading || (state.value?.saving ?? false)) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final notices = await _repository.fetch();
      return NoticeBoardState(notices: notices);
    });
    if (ref.mounted) state = result;
  }

  Future<bool> toggle(Notice notice) async {
    final current = state.value;
    if (current == null || current.saving) return true;
    if (current.expandedId == notice.id) {
      state = AsyncData(current.copyWith(expandedId: null));
      return true;
    }
    if (!notice.isRead) return _mark(notice.id, openId: notice.id);
    state = AsyncData(current.copyWith(expandedId: notice.id));
    return true;
  }

  void collapse() {
    final current = state.value;
    if (current == null || current.saving || current.expandedId == null) return;
    state = AsyncData(current.copyWith(expandedId: null));
  }

  Future<bool> retryOpen(String id) => _mark(id, openId: id);
  Future<bool> markAllRead() => _mark(null);

  Future<bool> _mark(String? id, {String? openId}) async {
    final current = state.value;
    if (current == null || current.saving) return true;
    final affected = current.notices.where(
      (notice) => !notice.isRead && (id == null || notice.id == id),
    );
    if (affected.isEmpty) return true;
    final affectedIds = affected.map((notice) => notice.id).toSet();

    final optimistic = current.copyWith(
      expandedId: openId ?? current.expandedId,
      saving: true,
      notices: [
        for (final notice in current.notices)
          if (affectedIds.contains(notice.id))
            notice.copyWith(isRead: true)
          else
            notice,
      ],
    );
    state = AsyncData(optimistic);

    try {
      if (id == null) {
        await _repository.markAllRead();
      } else {
        await _repository.markRead(id);
      }
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
      return false;
    }

    if (ref.mounted) state = AsyncData(optimistic.copyWith(saving: false));
    return true;
  }
}
