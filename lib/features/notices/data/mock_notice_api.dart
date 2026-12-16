import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Handles every request locally. The connectivity check only models offline
/// behavior and never contacts an external service.
final class MockNoticeApi implements HttpClientAdapter {
  MockNoticeApi({
    required this.loadAsset,
    required this.isOnline,
    required this.readIds,
    required this.writeIds,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  final Future<String> Function() loadAsset;
  final Future<bool> Function() isOnline;
  final Future<List<String>> Function() readIds;
  final Future<void> Function(List<String>) writeIds;
  final Duration loadDelay;
  final Duration saveDelay;

  bool failNextLoad = false;
  bool failNextSave = false;
  bool showEmpty = false;

  Future<List<Map<String, dynamic>>>? _initializing;
  Set<String> _read = {};

  Future<List<Map<String, dynamic>>> _initialize() async {
    final json = jsonDecode(await loadAsset()) as Map<String, dynamic>;
    final rows = (json['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    _read = {
      ...await readIds(),
      for (final row in rows)
        if (row['is_read'] == true) row['id'] as String,
    };
    final now = DateTime.now();
    return rows
        .map((row) {
          final hoursAgo = row.remove('published_hours_ago') as int?;
          final daysAgo = row.remove('published_days_ago') as int?;
          if (hoursAgo != null) {
            row['published_at'] = now
                .subtract(Duration(hours: hoursAgo))
                .toIso8601String();
          } else if (daysAgo != null) {
            final parts = (row['published_at'] as String)
                .split(':')
                .map(int.parse)
                .toList();
            row['published_at'] = DateTime(
              now.year,
              now.month,
              now.day - daysAgo,
              parts[0],
              parts[1],
              parts[2],
            ).toIso8601String();
          }
          return row;
        })
        .toList(growable: false);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isLoad = options.method == 'GET' && options.path == '/notices';
    final isSave = options.method == 'POST';
    final failThisLoad = isLoad && failNextLoad;
    final failThisSave = isSave && failNextSave;
    if (failThisLoad) failNextLoad = false;
    if (failThisSave) failNextSave = false;
    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);

    if (failThisLoad || failThisSave || !await isOnline()) {
      return _json(503, {'error': 'mock_unavailable'});
    }

    final List<Map<String, dynamic>> rows;
    try {
      rows = await (_initializing ??= _initialize());
    } catch (_) {
      _initializing = null;
      return _json(500, {'error': 'mock_data_unavailable'});
    }

    if (isLoad) {
      final unreadOnly = options.queryParameters['filter'] == 'unread';
      return _json(200, {
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': [
          if (!showEmpty)
            for (final row in rows)
              if (!unreadOnly || !_read.contains(row['id']))
                {...row, 'is_read': _read.contains(row['id'])},
        ],
      });
    }

    if (isSave && options.path == '/notices/read-all') {
      final next = {..._read, ...rows.map((row) => row['id'] as String)};
      final updated = next.length - _read.length;
      await _persist(next);
      return _json(200, {'updated': updated});
    }

    final segments = options.uri.pathSegments;
    if (isSave &&
        segments.length == 3 &&
        segments.first == 'notices' &&
        segments.last == 'read' &&
        rows.any((row) => row['id'] == segments[1])) {
      final id = segments[1];
      await _persist({..._read, id});
      return _json(200, {'id': id, 'is_read': true});
    }
    return _json(404, {'error': 'mock_route_not_found'});
  }

  Future<void> _persist(Set<String> next) async {
    if (next.length == _read.length) return;
    await writeIds(next.toList());
    _read = next;
  }

  ResponseBody _json(int status, Map<String, dynamic> data) =>
      ResponseBody.fromString(
        jsonEncode(data),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
