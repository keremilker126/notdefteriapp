import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:notdefteriapp/models/note.dart';


class NoteService {
  final String baseUrl = "http://localhost:5112/api/Note";

  Future<List<Note>> getNotes() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      Iterable list = json.decode(response.body);
      return list.map((json) => Note.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load notes");
    }
  }

  Future<Note> addNote(Note note) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "baslik": note.baslik,
        "icerik": note.icerik,
        "tarih": note.tarih.toIso8601String()
      }),
    );
    if (response.statusCode == 201) {
      return Note.fromJson(json.decode(response.body));
    } else {
      throw Exception("Failed to add note");
    }
  }

  Future<void> updateNote(Note note) async {
    final response = await http.put(
      Uri.parse("$baseUrl/${note.id}"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(note.toJson()),
    );
    if (response.statusCode != 204) {
      throw Exception("Failed to update note");
    }
  }

  Future<void> deleteNote(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    if (response.statusCode != 204) {
      throw Exception("Failed to delete note");
    }
  }
}
