import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/schedule_item.dart';

class TimetableApiService {
  static const String timetablesEndpoint =
      'https://6908876b2d902d0651b0b48d.mockapi.io/timetables';

  final http.Client _client;

  TimetableApiService({http.Client? client})
    : _client = client ?? http.Client();

  Future<List<ScheduleItem>> fetchTimetables() async {
    final response = await _client.get(Uri.parse(timetablesEndpoint));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ScheduleItem.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat timetables (code: ${response.statusCode})');
  }

  Future<ScheduleItem> createTimetable(ScheduleItem item) async {
    final response = await _client.post(
      Uri.parse(timetablesEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return ScheduleItem.fromJson(data);
    }
    throw Exception('Gagal menambah timetable (code: ${response.statusCode})');
  }

  Future<ScheduleItem> updateTimetable(ScheduleItem item) async {
    if (item.id == null) throw Exception('Timetable id null');

    final url = '$timetablesEndpoint/${item.id}';
    final response = await _client.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return ScheduleItem.fromJson(data);
    }
    throw Exception('Gagal mengubah timetable (code: ${response.statusCode})');
  }

  Future<void> deleteTimetable(String id) async {
    final url = '$timetablesEndpoint/$id';
    final response = await _client.delete(Uri.parse(url));

    if (response.statusCode == 200 || response.statusCode == 204) return;

    throw Exception('Gagal menghapus timetable (code: ${response.statusCode})');
  }
}
