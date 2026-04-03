import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../data/services/task_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Providers
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized');
});

final httpClientProvider = Provider<http.Client>((ref) {
  return http.Client();
});

final taskApiServiceProvider = Provider<TaskApiService>((ref) {
  final client = ref.watch(httpClientProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return TaskApiService(client, prefs);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final apiService = ref.watch(taskApiServiceProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return TaskRepositoryImpl(apiService, prefs);
});

// State Notifiers
class TasksState {
  final List<Task> tasks;
  final bool isLoading;
  final String? error;

  TasksState({
    required this.tasks,
    this.isLoading = false,
    this.error,
  });

  TasksState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? error,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TasksNotifier extends StateNotifier<TasksState> {
  final TaskRepository _repository;

  TasksNotifier(this._repository) : super(TasksState(tasks: []));

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final tasks = await _repository.getTasks();
      state = state.copyWith(tasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createTask(Task task) async {
    try {
      final createdTask = await _repository.createTask(task);
      final updatedTasks = [...state.tasks, createdTask];
      state = state.copyWith(tasks: updatedTasks);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTask(String id, Task updatedTask) async {
    try {
      final task = await _repository.updateTask(id, updatedTask);
      final updatedTasks = state.tasks.map((t) => t.id == id ? task : t).toList();
      state = state.copyWith(tasks: updatedTasks);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      final updatedTasks = state.tasks.where((t) => t.id != id).toList();
      state = state.copyWith(tasks: updatedTasks);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final tasksProvider = StateNotifierProvider<TasksNotifier, TasksState>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return TasksNotifier(repository);
});

// Individual task provider
class TaskDetailState {
  final Task? task;
  final bool isLoading;
  final String? error;

  TaskDetailState({
    this.task,
    this.isLoading = false,
    this.error,
  });

  TaskDetailState copyWith({
    Task? task,
    bool? isLoading,
    String? error,
  }) {
    return TaskDetailState(
      task: task ?? this.task,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TaskDetailNotifier extends StateNotifier<TaskDetailState> {
  final TaskRepository _repository;

  TaskDetailNotifier(this._repository) : super(TaskDetailState());

  Future<void> loadTask(String id) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final task = await _repository.getTask(id);
      state = state.copyWith(task: task, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateTask(Task updatedTask) async {
    if (state.task == null) return;

    try {
      final task = await _repository.updateTask(state.task!.id, updatedTask);
      state = state.copyWith(task: task);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final taskDetailProvider = StateNotifierProvider.family<TaskDetailNotifier, TaskDetailState, String>((ref, taskId) {
  final repository = ref.watch(taskRepositoryProvider);
  final notifier = TaskDetailNotifier(repository);
  notifier.loadTask(taskId);
  return notifier;
});