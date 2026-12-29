import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/media/greenora_image.dart';
import '../../../models/learning_topic.dart';
import '../../../providers/learning_provider.dart';

/// Full topic details screen with hero photo, structured sections,
/// interactive checklist, pro tip, bookmarking, and completion toggle.
class TopicDetailScreen extends ConsumerStatefulWidget {
  const TopicDetailScreen({
    super.key,
    required this.topicId,
  });

  final String topicId;

  @override
  ConsumerState<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends ConsumerState<TopicDetailScreen> {
  final Set<int> _checkedSteps = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final topics = ref.watch(learningTopicsProvider);

    LearningTopic? topic;
    for (final item in topics) {
      if (item.id == widget.topicId) {
        topic = item;
        break;
      }
    }

    if (topic == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Guide Details')),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: AppSpacing.huge,
                  color: palette.terracottaAccent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Topic not found', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Learning Hub'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = topic;
    final isBookmarked =
        ref.watch(bookmarkedTopicIdsProvider).contains(current.id);
    final isCompleted =
        ref.watch(completedTopicIdsProvider).contains(current.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Material(
                color: AppColors.white.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => context.pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.darkCocoa,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Material(
                  color: AppColors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark guide',
                    onPressed: () => ref
                        .read(bookmarkedTopicIdsProvider.notifier)
                        .toggle(current.id),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked
                          ? AppColors.terracotta
                          : AppColors.darkCocoa,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'learning_photo_${current.id}',
                    child: GreenoraImage(
                      networkUrl: current.photo.networkUrl,
                      fallbackAsset: current.photo.assetPath,
                      fallbackIcon: current.photo.fallbackIcon,
                      memCacheWidth: 960,
                      semanticLabel: current.title,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.darkCocoa.withValues(alpha: 0.2),
                          AppColors.darkCocoa.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.huge,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          Chip(label: Text(current.category.label)),
                          Chip(
                            backgroundColor: palette.plumContainer,
                            label: Text(current.difficulty.label),
                          ),
                          Chip(
                            backgroundColor: palette.creamSurface,
                            label: Text('${current.readMinutes} min read'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(current.title, style: theme.textTheme.displaySmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(current.summary, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: AppSpacing.xxl),

                      // Structured guide sections
                      for (final section in current.sections) ...[
                        Card(
                          child: Padding(
                            padding: AppSpacing.cardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  section.heading,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  section.content,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Action Checklist',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Card(
                        child: Column(
                          children: [
                            for (var i = 0;
                                i < current.checklistSteps.length;
                                i++) ...[
                              CheckboxListTile(
                                value: _checkedSteps.contains(i),
                                activeColor: AppColors.terracotta,
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _checkedSteps.add(i);
                                    } else {
                                      _checkedSteps.remove(i);
                                    }
                                  });
                                },
                                title: Text(
                                  current.checklistSteps[i],
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    decoration: _checkedSteps.contains(i)
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                              if (i != current.checklistSteps.length - 1)
                                const Divider(),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Pro tip callout
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.plumContainer,
                          borderRadius: AppSpacing.cardRadius,
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.tips_and_updates_outlined,
                              color: theme.colorScheme.tertiary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Grower Pro Tip',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: AppSpacing.xxs),
                                  Text(
                                    current.proTip,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: isCompleted
              ? OutlinedButton.icon(
                  onPressed: () => ref
                      .read(completedTopicIdsProvider.notifier)
                      .toggle(current.id),
                  icon: Icon(
                    Icons.check_circle_rounded,
                    color: palette.success,
                  ),
                  label: const Text('Completed'),
                )
              : ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(completedTopicIdsProvider.notifier)
                        .toggle(current.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('Marked "${current.title}" complete!'),
                        ),
                      );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark as Complete'),
                ),
        ),
      ),
    );
  }
}
