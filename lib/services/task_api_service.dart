import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class TaskApiService {
  static const String tasksEndpoint =
      'https://6908876b2d902d0651b0b48d.mockapi.io/tasks';

  final http.Client _client;

  TaskApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Task>> fetchTasks() async {
    final response = await _client.get(Uri.parse(tasksEndpoint));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Task.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat tugas (code: ${response.statusCode})');
  }

  Future<Task> createTask(Task task) async {
    final response = await _client.post(
      Uri.parse(tasksEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Task.fromJson(data);
    }
    throw Exception('Gagal menambah tugas (code: ${response.statusCode})');
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) throw Exception('Task id null');

    final url = '$tasksEndpoint/${task.id}';
    final response = await _client.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah tugas (code: ${response.statusCode})');
    }
  }

  Future<void> deleteTask(String id) async {
    final url = '$tasksEndpoint/$id';
    final response = await _client.delete(Uri.parse(url));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus tugas (code: ${response.statusCode})');
    }
  }
}
