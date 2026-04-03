import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/task_api_service.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<Task> getTask(String id);
  Future<Task> createTask(Task task);
  Future<Task> updateTask(String id, Task task);
  Future<void> deleteTask(String id);
}

class TaskRepositoryImpl implements TaskRepository {
  final TaskApiService _apiService;
  final SharedPreferences _prefs;

  static const String _tasksCacheKey = 'cached_tasks';
  static const String _lastFetchKey = 'last_tasks_fetch';
  static const Duration _cacheDuration = Duration(minutes: 5);

  TaskRepositoryImpl(this._apiService, this._prefs);

  @override
  Future<List<Task>> getTasks() async {
    try {
      // Try to get from cache first
      final cachedTasks = await _getCachedTasks();
      if (cachedTasks != null) {
        return cachedTasks;
      }

      // Fetch from API
      final tasks = await _apiService.getTasks();

      // Cache the results
      await _cacheTasks(tasks);

      return tasks;
    } catch (e) {
      // If API fails, try to return cached data
      final cachedTasks = await _getCachedTasks();
      if (cachedTasks != null) {
        return cachedTasks;
      }
      rethrow;
    }
  }

  @override
  Future<Task> getTask(String id) async {
    try {
      return await _apiService.getTask(id);
    } catch (e) {
      // Could implement local cache for individual tasks if needed
      rethrow;
    }
  }

  @override
  Future<Task> createTask(Task task) async {
    final createdTask = await _apiService.createTask(task);

    // Invalidate cache since we have new data
    await _invalidateCache();

    return createdTask;
  }

  @override
  Future<Task> updateTask(String id, Task task) async {
    final updatedTask = await _apiService.updateTask(id, task);

    // Invalidate cache since data has changed
    await _invalidateCache();

    return updatedTask;
  }

  @override
  Future<void> deleteTask(String id) async {
    await _apiService.deleteTask(id);

    // Invalidate cache since data has changed
    await _invalidateCache();
  }

  Future<List<Task>?> _getCachedTasks() async {
    final lastFetchStr = _prefs.getString(_lastFetchKey);
    if (lastFetchStr == null) return null;

    final lastFetch = DateTime.parse(lastFetchStr);
    if (DateTime.now().difference(lastFetch) > _cacheDuration) return null;

    final cachedData = _prefs.getString(_tasksCacheKey);
    if (cachedData == null) return null;

    try {
      final tasksJson = json.decode(cachedData) as List;
      return tasksJson.map((task) => Task.fromJson(task)).toList();
    } catch (e) {
      return null;
    }
  }

  Future<void> _cacheTasks(List<Task> tasks) async {
    final tasksJson = json.encode(tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_tasksCacheKey, tasksJson);
    await _prefs.setString(_lastFetchKey, DateTime.now().toIso8601String());
  }

  Future<void> _invalidateCache() async {
    await _prefs.remove(_tasksCacheKey);
    await _prefs.remove(_lastFetchKey);
  }
}