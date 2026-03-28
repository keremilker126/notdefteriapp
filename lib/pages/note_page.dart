import 'package:flutter/material.dart';
import 'package:notdefteriapp/models/note.dart';
import 'package:notdefteriapp/services/note_service.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final NoteService service = NoteService();
  late Future<List<Note>> notesFuture;

  final TextEditingController baslikController = TextEditingController();
  final TextEditingController icerikController = TextEditingController();

  @override
  void initState() {
    super.initState();
    notesFuture = service.getNotes();
  }

  void _refreshNotes() {
    setState(() {
      notesFuture = service.getNotes();
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _addNote() async {
    final note = Note(
      id: 0,
      baslik: baslikController.text,
      icerik: icerikController.text,
      tarih: DateTime.now(),
    );
    await service.addNote(note);
    baslikController.clear();
    icerikController.clear();
    _refreshNotes();
    _showSnack("Not eklendi");
  }

  void _editNote(Note note) async {
    baslikController.text = note.baslik;
    icerikController.text = note.icerik;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Notu Düzenle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: baslikController, decoration: const InputDecoration(labelText: "Başlık")),
            TextField(controller: icerikController, decoration: const InputDecoration(labelText: "İçerik")),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Kaydet"),
            onPressed: () async {
              final updated = Note(
                id: note.id,
                baslik: baslikController.text,
                icerik: icerikController.text,
                tarih: DateTime.now(),
              );
              await service.updateNote(updated);
              Navigator.pop(context);
              _refreshNotes();
              _showSnack("Not güncellendi");
            },
          ),
        ],
      ),
    );
  }

  void _deleteNote(int id) async {
    await service.deleteNote(id);
    _refreshNotes();
    _showSnack("Not silindi");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notlar",style: TextStyle(color: Colors.white),),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: FutureBuilder<List<Note>>(
        future: notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Henüz not yok"));
          }

          final notes = snapshot.data!;
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  title: Text(
                    note.baslik,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      note.icerik,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.orange), onPressed: () => _editNote(note)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteNote(note.id)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add,color: Colors.white, ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Yeni Not"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: baslikController, decoration: const InputDecoration(labelText: "Başlık")),
                  TextField(controller: icerikController, decoration: const InputDecoration(labelText: "İçerik")),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text("Ekle"),
                  onPressed: () {
                    _addNote();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
