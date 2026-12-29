import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../models/gardening_task_item.dart';

/// Result returned from [showTaskEditorSheet] when user saves a task.
class TaskEditorResult {
  const TaskEditorResult({
    required this.title,
    required this.description,
    required this.dueDate,
  });

  final String title;
  final String description;
  final DateTime dueDate;
}

/// Opens a modal sheet to create a new task or edit an [existingTask].
Future<TaskEditorResult?> showTaskEditorSheet(
  BuildContext context, {
  GardeningTaskItem? existingTask,
}) {
  return showModalBottomSheet<TaskEditorResult>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _TaskEditorSheet(existingTask: existingTask),
  );
}

class _TaskEditorSheet extends StatefulWidget {
  const _TaskEditorSheet({this.existingTask});

  final GardeningTaskItem? existingTask;

  @override
  State<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<_TaskEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late DateTime _dueDate;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _titleController =
        TextEditingController(text: widget.existingTask?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.existingTask?.description ?? '');
    _dueDate = widget.existingTask?.dueDate ?? today;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  void _setOffsetDays(int days) {
    final now = DateTime.now();
    setState(() {
      _dueDate = DateTime(now.year, now.month, now.day + days);
    });
  }

  bool _isSameDayOffset(int days) {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month, now.day + days);
    return _dueDate.year == target.year &&
        _dueDate.month == target.month &&
        _dueDate.day == target.day;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      TaskEditorResult(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<GreenoraPalette>()!;
    final formatted = DateFormat('EEE, MMM d, y').format(_dueDate);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      _isEditing ? 'Edit Task' : 'New Gardening Task',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _titleController,
                  maxLength: 80,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
                    hintText: 'e.g., Repot mint seedling',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Please enter a task title.';
                    if (trimmed.length < 3) {
                      return 'Title must be at least 3 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    hintText: 'Add helpful notes, tools, or watering cues...',
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return 'Please add a short task description.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Due Date', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: const Text('Today'),
                      selected: _isSameDayOffset(0),
                      onSelected: (_) => _setOffsetDays(0),
                    ),
                    ChoiceChip(
                      label: const Text('Tomorrow'),
                      selected: _isSameDayOffset(1),
                      onSelected: (_) => _setOffsetDays(1),
                    ),
                    ChoiceChip(
                      label: const Text('In 7 days'),
                      selected: _isSameDayOffset(7),
                      onSelected: (_) => _setOffsetDays(7),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: AppSpacing.inputRadius,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: AppSpacing.inputRadius,
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: palette.terracottaAccent,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            formatted,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          'Change',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.terracottaAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: Icon(
                          _isEditing ? Icons.save_outlined : Icons.add_rounded,
                          size: 18,
                        ),
                        label: Text(_isEditing ? 'Save Changes' : 'Add Task'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
