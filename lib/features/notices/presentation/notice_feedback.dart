import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/notice_theme.dart';

class NoticeMessage extends StatelessWidget {
  const NoticeMessage({
    super.key,
    required this.icon,
    required this.titleKey,
    required this.messageKey,
    this.retry,
  });

  final IconData icon;
  final String titleKey;
  final String messageKey;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.only(
              top: NoticeSpacing.xxl,
              left: NoticeSpacing.inset,
              right: NoticeSpacing.inset,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 61,
                  backgroundColor: retry == null
                      ? colors.primaryContainer
                      : colors.errorContainer,
                  child: Icon(
                    icon,
                    size: 50,
                    color: retry == null
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: NoticeSpacing.md),
                Text(
                  context.tr(titleKey),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: NoticeSpacing.sm),
                SizedBox(
                  width: 310,
                  child: Text(
                    context.tr(messageKey),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (retry != null) ...[
                  const SizedBox(height: NoticeSpacing.sm),
                  FilledButton(
                    onPressed: retry,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(108, 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: NoticeSpacing.xl,
                      ),
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(context.tr('retry')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).extension<NoticeColors>()!.placeholder;
    return Semantics(
      liveRegion: true,
      label: context.tr('loading'),
      excludeSemantics: true,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          NoticeSpacing.inset,
          NoticeSpacing.sm,
          38,
          NoticeSpacing.inset,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, _) => Row(
          children: [
            _block(fill, 72, width: 72, radius: 18),
            const SizedBox(width: NoticeSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(fill, 17, width: double.infinity),
                  const SizedBox(height: NoticeSpacing.sm),
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: _block(fill, 17),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _block(
    Color fill,
    double height, {
    double? width,
    double radius = 9,
  }) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
