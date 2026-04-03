import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/task.dart';
import '../../state/task_providers.dart';
import '../widgets/task_card.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_message.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';
  String _selectedPriority = 'all';

  @override
  void initState() {
    super.initState();
    // Load tasks when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tasksProvider.notifier).loadTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Task> _filterTasks(List<Task> tasks) {
    return tasks.where((task) {
      // Search filter
      final matchesSearch = _searchController.text.isEmpty ||
          task.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchController.text.toLowerCase());

      // Status filter
      final matchesStatus = _selectedStatus == 'all' || task.status == _selectedStatus;

      // Priority filter
      final matchesPriority = _selectedPriority == 'all' || task.priority == _selectedPriority;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(tasksProvider.notifier).loadTasks(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surfaceColor,
            child: Column(
              children: [
                // Search Field
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search tasks...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: 12),

                // Filter Row
                Row(
                  children: [
                    // Status Filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Status')),
                          DropdownMenuItem(value: AppConstants.statusPending, child: Text('Pending')),
                          DropdownMenuItem(value: AppConstants.statusInProgress, child: Text('In Progress')),
                          DropdownMenuItem(value: AppConstants.statusCompleted, child: Text('Completed')),
                        ],
                        onChanged: (value) => setState(() => _selectedStatus = value!),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Priority Filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Priority')),
                          DropdownMenuItem(value: AppConstants.priorityLow, child: Text('Low')),
                          DropdownMenuItem(value: AppConstants.priorityMedium, child: Text('Medium')),
                          DropdownMenuItem(value: AppConstants.priorityHigh, child: Text('High')),
                        ],
                        onChanged: (value) => setState(() => _selectedPriority = value!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Task List
          Expanded(
            child: tasksState.isLoading
                ? const LoadingIndicator()
                : tasksState.error != null
                    ? ErrorMessage(
                        message: tasksState.error!,
                        onRetry: () => ref.read(tasksProvider.notifier).loadTasks(),
                      )
                    : _buildTaskList(_filterTasks(tasksState.tasks)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToTaskDetail(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text('No tasks found'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(
          task: task,
          onTap: () => _navigateToTaskDetail(context, task.id),
        );
      },
    );
  }

  void _navigateToTaskDetail(BuildContext context, String? taskId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(taskId: taskId),
      ),
    ).then((_) {
      // Refresh tasks when returning from detail screen
      ref.read(tasksProvider.notifier).loadTasks();
    });
  }
}