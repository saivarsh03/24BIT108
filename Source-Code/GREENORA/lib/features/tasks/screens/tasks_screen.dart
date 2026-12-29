import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../models/gardening_task_item.dart';
import '../../../providers/tasks_provider.dart';
import '../widgets/task_editor_sheet.dart';

/// Full Gardening Task Manager separating Pending and Completed tasks,
/// supporting create, edit, delete, due dates, completion toggle, and local saving.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  Future<void> _createTask(BuildContext context, WidgetRef ref) async {
    final result = await showTaskEditorSheet(context);
    if (result == null || !context.mounted) return;
    ref.read(tasksManagerProvider.notifier).addTask(
          title: result.title,
          description: result.description,
          dueDate: result.dueDate,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${result.title}".')),
      );
  }

  Future<void> _editTask(
    BuildContext context,
    WidgetRef ref,
    GardeningTaskItem task,
  ) async {
    final result = await showTaskEditorSheet(context, existingTask: task);
    if (result == null || !context.mounted) return;
    ref.read(tasksManagerProvider.notifier).updateTask(
          id: task.id,
          title: result.title,
          description: result.description,
          dueDate: result.dueDate,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Updated "${result.title}".')),
      );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    GardeningTaskItem task,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text(
          '"${task.title}" will be permanently removed from your task list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    ref.read(tasksManagerProvider.notifier).deleteTask(task.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Deleted "${task.title}".')),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tasks = ref.watch(tasksManagerProvider);

    final pending = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final completed = tasks.where((t) => t.isCompleted).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text('Gardening Tasks', style: theme.textTheme.headlineSmall),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: TextButton.icon(
                onPressed: () => _createTask(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Task'),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Pending (${pending.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TaskListTab(
              tasks: pending,
              emptyIcon: Icons.task_alt_rounded,
              emptyTitle: 'All caught up!',
              emptyMessage: 'Tap New Task to schedule your next plant care step.',
              onToggle: (id) =>
                  ref.read(tasksManagerProvider.notifier).toggleCompleted(id),
              onEdit: (task) => _editTask(context, ref, task),
              onDelete: (task) => _confirmDelete(context, ref, task),
            ),
            _TaskListTab(
              tasks: completed,
              emptyIcon: Icons.history_rounded,
              emptyTitle: 'No completed tasks yet',
              emptyMessage:
                  'Check off pending gardening tasks to track them here.',
              onToggle: (id) =>
                  ref.read(tasksManagerProvider.notifier).toggleCompleted(id),
              onEdit: (task) => _editTask(context, ref, task),
              onDelete: (task) => _confirmDelete(context, ref, task),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _createTask(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Task'),
        ),
      ),
    );
  }
}

class _TaskListTab extends StatelessWidget {
  const _TaskListTab({
    required this.tasks,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final List<GardeningTaskItem> tasks;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<String> onToggle;
  final ValueChanged<GardeningTaskItem> onEdit;
  final ValueChanged<GardeningTaskItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;

    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                emptyIcon,
                size: AppSpacing.huge,
                color: palette.terracottaAccent,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(emptyTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            96,
          ),
          itemCount: tasks.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final task = tasks[index];
            final isOverdue = task.isOverdue;

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: task.isCompleted,
                          activeColor: palette.success,
                          onChanged: (_) => onToggle(task.id),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  task.description,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: task.isCompleted
                                ? palette.creamSurface
                                : isOverdue
                                    ? theme.colorScheme.error
                                        .withValues(alpha: 0.14)
                                    : palette.peachContainer,
                            borderRadius: AppSpacing.chipRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: isOverdue
                                    ? theme.colorScheme.error
                                    : palette.terracottaAccent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                isOverdue
                                    ? 'Overdue · ${task.formattedDueDate}'
                                    : task.formattedDueDate,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isOverdue
                                      ? theme.colorScheme.error
                                      : theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Edit task',
                          onPressed: () => onEdit(task),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Delete task',
                          onPressed: () => onDelete(task),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
