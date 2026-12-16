import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';

final class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final rows = response.data!['notices'] as List<dynamic>;
    return rows
        .map((value) {
          final row = value as Map<String, dynamic>;
          return Notice(
            id: row['id'] as String,
            category: NoticeCategory.values.byName(row['category'] as String),
            titleEn: row['title_en'] as String,
            titleBn: row['title_bn'] as String,
            bodyEn: row['body_en'] as String,
            bodyBn: row['body_bn'] as String,
            publishedAt: row['published_at'] as String,
            isRead: row['is_read'] as bool,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> markRead(String id) async {
    await _dio.post<void>('/notices/${Uri.encodeComponent(id)}/read');
  }

  @override
  Future<void> markAllRead() async {
    await _dio.post<void>('/notices/read-all');
  }
}
