import 'dart:convert';
import 'package:http/http.dart' as http;
import 'note.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // NOT localhost!

  // Android emulator; use your IP for real device/web

  static Future<List<Note>> fetchNotes() async {
    final url = Uri.parse('$baseUrl/notes');
    print("📡 Sending request to $url");
    final response = await http.get(url);

    print("📥 Response code: ${response.statusCode}");
    print("📥 Body: ${response.body}");

    if (response.statusCode == 200) {
      List jsonData = json.decode(response.body);
      return jsonData.map((note) => Note.fromJson(note)).toList();
    } else {
      throw Exception('Failed to load notes');
    }
  }

  static Future<void> addNote(Note note) async {
    final response = await http.post(
      Uri.parse('$baseUrl/notes'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(note.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add note');
    }
  }

  static Future<void> updateNote(Note note) async {
    final response = await http.put(
      Uri.parse('$baseUrl/notes/${note.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(note.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update note');
    }
  }

  static Future<void> deleteNote(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/notes/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete note');
    }
  }
}
