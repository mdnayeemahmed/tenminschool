import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notice_theme.dart';
import '../domain/notice.dart';
import '../notice_providers.dart';
import 'notice_board_controller.dart';
import 'notice_card.dart';
import 'notice_feedback.dart';

enum _BoardAction { english, bangla, failLoad, failSave, empty, normal }

enum _NoticeFilter { all, unread, exams, classes }

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  _NoticeFilter _filter = _NoticeFilter.all;

  NoticeBoardController get _controller =>
      ref.read(noticeBoardControllerProvider.notifier);

  Future<void> _save(
    Future<bool> Function() operation, {
    required Future<bool> Function() retry,
    required String errorKey,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final succeeded = await operation();
    if (!mounted || succeeded) return;
    messenger.showSnackBar(
      SnackBar(
        margin: const EdgeInsets.fromLTRB(
          NoticeSpacing.inset,
          0,
          NoticeSpacing.inset,
          NoticeSpacing.md,
        ),
        content: Text(context.tr(errorKey)),
        action: SnackBarAction(
          label: context.tr('retry_action'),
          onPressed: () => _save(retry, retry: retry, errorKey: errorKey),
        ),
      ),
    );
  }

  void _applyAction(_BoardAction action, NoticeDemoControls? demo) {
    if (action == _BoardAction.english || action == _BoardAction.bangla) {
      context.setLocale(Locale(action == _BoardAction.english ? 'en' : 'bn'));
      return;
    }
    if (demo == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    switch (action) {
      case _BoardAction.english || _BoardAction.bangla:
        return;
      case _BoardAction.failLoad:
        demo.armLoadFailure();
        messenger.showSnackBar(
          SnackBar(content: Text(context.tr('load_failure_armed'))),
        );
      case _BoardAction.failSave:
        demo.armSaveFailure();
        messenger.showSnackBar(
          SnackBar(content: Text(context.tr('save_failure_armed'))),
        );
      case _BoardAction.empty:
        demo.setEmpty(true);
        _controller.reload();
      case _BoardAction.normal:
        demo.setEmpty(false);
        _controller.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(noticeBoardControllerProvider);
    final demo = ref.watch(noticeDemoControlsProvider);
    final data = board.value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: PopupMenuButton<_BoardAction>(
          tooltip: context.tr('board_options'),
          onSelected: (action) => _applyAction(action, demo),
          itemBuilder: (context) => [
            CheckedPopupMenuItem(
              value: _BoardAction.english,
              checked: context.locale.languageCode == 'en',
              child: Text(context.tr('english')),
            ),
            CheckedPopupMenuItem(
              value: _BoardAction.bangla,
              checked: context.locale.languageCode == 'bn',
              child: Text(context.tr('bangla')),
            ),
            if (demo != null) ...[
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _BoardAction.failLoad,
                child: Text(context.tr('fail_load')),
              ),
              PopupMenuItem(
                value: _BoardAction.failSave,
                child: Text(context.tr('fail_save')),
              ),
              PopupMenuItem(
                value: _BoardAction.empty,
                enabled: !board.isLoading && !(data?.saving ?? false),
                child: Text(context.tr('show_empty')),
              ),
              PopupMenuItem(
                value: _BoardAction.normal,
                enabled: !board.isLoading && !(data?.saving ?? false),
                child: Text(context.tr('normal_response')),
              ),
            ],
          ],
          child: Text(context.tr('notices')),
        ),
        actions: [
          if (data != null && data.notices.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: NoticeSpacing.inset),
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onPressed: data.unreadCount == 0 || data.saving
                    ? null
                    : () => _save(
                        _controller.markAllRead,
                        retry: _controller.markAllRead,
                        errorKey: 'save_all_error',
                      ),
                child: Text(context.tr('mark_all')),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: NoticeSpacing.maxWidth),
            child: Column(
              children: [
                if (data != null && data.notices.isNotEmpty)
                  _buildFilters(data.unreadCount),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _controller.reload,
                    child: board.when(
                      loading: () => const NoticeSkeleton(),
                      error: (_, _) => NoticeMessage(
                        icon: Icons.warning_amber_rounded,
                        titleKey: 'load_error_title',
                        messageKey: 'load_error_message',
                        retry: _controller.reload,
                      ),
                      data: _buildNotices,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NoticeSpacing.inset,
        NoticeSpacing.sm,
        NoticeSpacing.inset,
        NoticeSpacing.md,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: NoticeSpacing.sm,
              runSpacing: NoticeSpacing.sm,
              children: [
                _filterChip(_NoticeFilter.all, 'all'),
                _filterChip(_NoticeFilter.unread, 'unread', count: count),
                _filterChip(_NoticeFilter.exams, 'category.exams'),
              ],
            ),
            const SizedBox(height: NoticeSpacing.sm),
            _filterChip(_NoticeFilter.classes, 'category.classes'),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(_NoticeFilter filter, String label, {int? count}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = _filter == filter;
    final digits = count == null
        ? null
        : NumberFormat.decimalPattern(context.locale.toString()).format(count);

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.outline,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: () {
            if (selected) return;
            _controller.collapse();
            setState(() => _filter = filter);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NoticeSpacing.inset,
              vertical: NoticeSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(label),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                ),
                if (digits != null) ...[
                  const SizedBox(width: NoticeSpacing.xs),
                  Semantics(
                    liveRegion: true,
                    label: context.tr('unread_count', args: [digits]),
                    excludeSemantics: true,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: selected
                            ? colors.onPrimary
                            : colors.primaryContainer,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        child: Text(
                          digits,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 13,
                            color: selected
                                ? colors.primary
                                : colors.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _matches(Notice notice, String? expandedId) => switch (_filter) {
    _NoticeFilter.all => true,
    _NoticeFilter.unread => !notice.isRead || expandedId == notice.id,
    _NoticeFilter.exams => notice.category == NoticeCategory.exams,
    _NoticeFilter.classes => notice.category == NoticeCategory.classes,
  };

  Widget _buildNotices(NoticeBoardState data) {
    if (data.notices.isEmpty) {
      return const NoticeMessage(
        icon: Icons.campaign_rounded,
        titleKey: 'empty_title',
        messageKey: 'empty_message',
      );
    }
    final visible = [
      for (final notice in data.notices)
        if (_matches(notice, data.expandedId)) notice,
    ];
    if (visible.isEmpty) {
      return _filter == _NoticeFilter.unread
          ? const NoticeMessage(
              icon: Icons.done_all_rounded,
              titleKey: 'caught_up_title',
              messageKey: 'caught_up_message',
            )
          : const NoticeMessage(
              icon: Icons.campaign_rounded,
              titleKey: 'empty_category_title',
              messageKey: 'empty_category_message',
            );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        NoticeSpacing.inset,
        0,
        NoticeSpacing.inset,
        NoticeSpacing.xl,
      ),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: NoticeSpacing.md),
      itemBuilder: (context, index) {
        final notice = visible[index];
        return NoticeCard(
          key: ValueKey(notice.id),
          notice: notice,
          expanded: data.expandedId == notice.id,
          onTap: data.saving
              ? null
              : () => _save(
                  () => _controller.toggle(notice),
                  retry: () => _controller.retryOpen(notice.id),
                  errorKey: 'save_error',
                ),
        );
      },
    );
  }
}
