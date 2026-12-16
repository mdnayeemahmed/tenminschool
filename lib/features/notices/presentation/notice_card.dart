import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/notice_theme.dart';
import '../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final noticeColors = theme.extension<NoticeColors>()!;
    final locale = context.locale;
    final bangla = locale.languageCode == 'bn';
    final emphasized = !notice.isRead || expanded;
    final timeLabel = _timeLabel(context, locale.toString());
    final category = context.tr('category.${notice.category.name}');

    final icon = switch (notice.category) {
      NoticeCategory.classes => Icons.videocam_rounded,
      NoticeCategory.general => Icons.description_rounded,
      NoticeCategory.exams => Icons.campaign_rounded,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NoticeSpacing.radius),
            side: BorderSide(
              color: emphasized
                  ? noticeColors.cardBorder
                  : noticeColors.readBorder,
              width: 1.4,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(NoticeSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: emphasized
                            ? colors.primaryContainer
                            : noticeColors.readIconBackground,
                        borderRadius: BorderRadius.circular(NoticeSpacing.md),
                      ),
                      child: Icon(
                        icon,
                        size: 30,
                        color: emphasized
                            ? colors.onPrimaryContainer
                            : noticeColors.readDetails,
                      ),
                    ),
                    const SizedBox(width: NoticeSpacing.lg),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 192),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bangla ? notice.titleBn : notice.titleEn,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: emphasized
                                      ? colors.onSurface
                                      : noticeColors.readTitle,
                                ),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 164,
                                ),
                                child: Text(
                                  context.tr(
                                    'notice_metadata',
                                    args: [timeLabel, category],
                                  ),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: emphasized
                                        ? colors.onSurfaceVariant
                                        : noticeColors.readDetails,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!notice.isRead) ...[
                      const SizedBox(width: NoticeSpacing.sm),
                      Text(
                        context.tr('new_notice'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: NoticeSpacing.md),
                  child: Text(
                    bangla ? notice.bodyBn : notice.bodyEn,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  String _timeLabel(BuildContext context, String locale) {
    final published = DateTime.tryParse(notice.publishedAt)?.toLocal();
    if (published == null) {
      final clock = DateFormat(
        'HH:mm:ss',
        'en',
      ).parseStrict(notice.publishedAt);
      return DateFormat.jm(locale).format(clock);
    }

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final day = DateTime.utc(published.year, published.month, published.day);
    final daysAgo = today.difference(day).inDays;
    final elapsed = now.difference(published);

    if (elapsed >= Duration.zero && elapsed < const Duration(hours: 12)) {
      if (elapsed.inHours == 0) return context.tr('published_recently');
      return context.tr(
        'published_hours_ago',
        args: [NumberFormat.decimalPattern(locale).format(elapsed.inHours)],
      );
    }
    if (daysAgo == 1) return context.tr('published_yesterday');
    if (daysAgo > 1 && daysAgo < 7) {
      return DateFormat.E(locale).format(published);
    }
    if (daysAgo == 0) return DateFormat.jm(locale).format(published);
    return DateFormat.yMMMd(locale).format(published);
  }
}
