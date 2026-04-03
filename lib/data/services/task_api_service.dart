import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/task.dart';

class TaskApiService {
  final http.Client _client;
  final SharedPreferences _prefs;

  TaskApiService(this._client, this._prefs);

  Future<String?> _getToken() async {
    return _prefs.getString(AppConstants.tokenKey);
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<Task>> getTasks() async {
    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.tasksEndpoint}'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final tasks = data['data'] as List;
          return tasks.map((task) => Task.fromJson(task)).toList();
        }
        throw Exception(data['message'] ?? 'Failed to load tasks');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (response.statusCode == 403) {
        throw Exception('Forbidden: You do not have permission to view tasks');
      }
      throw Exception('Failed to load tasks (${response.statusCode})');
    } on SocketException catch (_) {
      throw Exception('Network error: No internet connection');
    } catch (e) {
      throw Exception('Error loading tasks: $e');
    }
  }

  Future<Task> getTask(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.tasksEndpoint}/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Task.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to load task');
      } else if (response.statusCode == 404) {
        throw Exception('Task not found');
      }
      throw Exception('Failed to load task (${response.statusCode})');
    } on SocketException catch (_) {
      throw Exception('Network error: No internet connection');
    } catch (e) {
      throw Exception('Error loading task: $e');
    }
  }

  Future<Task> createTask(Task task) async {
    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.tasksEndpoint}'),
        headers: headers,
        body: json.encode({
          'title': task.title,
          'description': task.description,
          'assignedTo': task.assignedTo,
          'dueDate': task.dueDate.toIso8601String(),
          'priority': task.priority,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Task.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to create task');
      } else if (response.statusCode == 400) {
        throw Exception('Invalid task data');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      }
      throw Exception('Failed to create task (${response.statusCode})');
    } on SocketException catch (_) {
      throw Exception('Network error: No internet connection');
    } catch (e) {
      throw Exception('Error creating task: $e');
    }
  }

  Future<Task> updateTask(String id, Task task) async {
    try {
      final headers = await _getHeaders();
      final response = await _client.put(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.tasksEndpoint}/$id'),
        headers: headers,
        body: json.encode({
          'title': task.title,
          'description': task.description,
          'assignedTo': task.assignedTo,
          'status': task.status,
          'dueDate': task.dueDate.toIso8601String(),
          'priority': task.priority,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Task.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to update task');
      } else if (response.statusCode == 400) {
        throw Exception('Invalid task data');
      } else if (response.statusCode == 404) {
        throw Exception('Task not found');
      }
      throw Exception('Failed to update task (${response.statusCode})');
    } on SocketException catch (_) {
      throw Exception('Network error: No internet connection');
    } catch (e) {
      throw Exception('Error updating task: $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      final headers = await _getHeaders();
      final response = await _client.delete(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.tasksEndpoint}/$id'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final data = json.decode(response.body);
        if (response.statusCode == 404) {
          throw Exception('Task not found');
        }
        throw Exception(data['message'] ?? 'Failed to delete task (${response.statusCode})');
      }
    } on SocketException catch (_) {
      throw Exception('Network error: No internet connection');
    } catch (e) {
      throw Exception('Error deleting task: $e');
    }
  }
}