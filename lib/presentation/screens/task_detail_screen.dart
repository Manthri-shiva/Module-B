import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task.dart';
import '../../state/task_providers.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String? taskId; // null for creating new task

  const TaskDetailScreen({super.key, this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignedToController = TextEditingController();

  String _status = AppConstants.statusPending;
  String _priority = AppConstants.priorityMedium;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.taskId == null; // New task = editing mode

    if (widget.taskId != null) {
      // Load existing task
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(taskDetailProvider(widget.taskId!).notifier).loadTask(widget.taskId!);
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assignedToController.dispose();
    super.dispose();
  }

  void _populateForm(Task task) {
    _titleController.text = task.title;
    _descriptionController.text = task.description;
    _assignedToController.text = task.assignedTo;
    _status = task.status;
    _priority = task.priority;
    _dueDate = task.dueDate;
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dueDate),
      );

      if (timePicked != null) {
        setState(() {
          _dueDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final task = Task(
        id: widget.taskId ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        assignedTo: _assignedToController.text.trim(),
        createdBy: '', // Will be set by backend
        status: _status,
        dueDate: _dueDate,
        priority: _priority,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.taskId == null) {
        // Create new task
        await ref.read(tasksProvider.notifier).createTask(task);
      } else {
        // Update existing task
        await ref.read(taskDetailProvider(widget.taskId!).notifier).updateTask(task);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving task: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.taskId != null) {
      final taskState = ref.watch(taskDetailProvider(widget.taskId!));

      if (taskState.isLoading) {
        return const Scaffold(body: LoadingIndicator());
      }

      if (taskState.error != null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Task Details')),
          body: ErrorMessage(
            message: taskState.error!,
            onRetry: () => ref.read(taskDetailProvider(widget.taskId!).notifier).loadTask(widget.taskId!),
          ),
        );
      }

      if (taskState.task != null && !_isEditing) {
        _populateForm(taskState.task!);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.taskId == null ? 'New Task' : 'Task Details'),
        actions: [
          if (widget.taskId != null && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              onPressed: _isSaving ? null : _saveTask,
            ),
        ],
      ),
      body: _isEditing ? _buildEditForm() : _buildViewMode(),
    );
  }

  Widget _buildViewMode() {
    final task = ref.watch(taskDetailProvider(widget.taskId!)).task;
    if (task == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            task.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // Status and Priority
          Row(
            children: [
              _buildStatusChip(task.status),
              const SizedBox(width: 12),
              _buildPriorityChip(task.priority),
            ],
          ),

          const SizedBox(height: 16),

          // Due Date
          Row(
            children: [
              const Icon(Icons.calendar_today),
              const SizedBox(width: 8),
              Text(
                DateFormat(AppConstants.displayDateTimeFormat).format(task.dueDate),
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Assigned To
          Row(
            children: [
              const Icon(Icons.person),
              const SizedBox(width: 8),
              Text(
                task.assignedTo,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Description
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.description,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Description is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Assigned To
            TextFormField(
              controller: _assignedToController,
              decoration: const InputDecoration(
                labelText: 'Assigned To',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Assigned to is required';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Due Date Picker
            InkWell(
              onTap: () => _selectDueDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Due Date & Time',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  DateFormat(AppConstants.displayDateTimeFormat).format(_dueDate),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Status Dropdown
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: AppConstants.statusPending, child: Text('Pending')),
                DropdownMenuItem(value: AppConstants.statusInProgress, child: Text('In Progress')),
                DropdownMenuItem(value: AppConstants.statusCompleted, child: Text('Completed')),
              ],
              onChanged: (value) => setState(() => _status = value!),
            ),

            const SizedBox(height: 16),

            // Priority Dropdown
            DropdownButtonFormField<String>(
              value: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: AppConstants.priorityLow, child: Text('Low')),
                DropdownMenuItem(value: AppConstants.priorityMedium, child: Text('Medium')),
                DropdownMenuItem(value: AppConstants.priorityHigh, child: Text('High')),
              ],
              onChanged: (value) => setState(() => _priority = value!),
            ),

            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveTask,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Save Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case AppConstants.statusPending:
        color = AppTheme.pendingColor;
        label = 'Pending';
        break;
      case AppConstants.statusInProgress:
        color = AppTheme.inProgressColor;
        label = 'In Progress';
        break;
      case AppConstants.statusCompleted:
        color = AppTheme.completedColor;
        label = 'Completed';
        break;
      default:
        color = Colors.grey;
        label = 'Unknown';
    }

    return Chip(
      label: Text(label),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
    String label;

    switch (priority) {
      case AppConstants.priorityHigh:
        color = AppTheme.highPriorityColor;
        label = 'High Priority';
        break;
      case AppConstants.priorityMedium:
        color = AppTheme.mediumPriorityColor;
        label = 'Medium Priority';
        break;
      case AppConstants.priorityLow:
        color = AppTheme.lowPriorityColor;
        label = 'Low Priority';
        break;
      default:
        color = Colors.grey;
        label = 'Unknown';
    }

    return Chip(
      label: Text(label),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color),
    );
  }
}