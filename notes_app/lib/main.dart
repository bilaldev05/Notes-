import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'api_service.dart';
import 'note.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});
  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    try {
      final notes = await ApiService.fetchNotes();
      print("✅ Notes fetched: $notes");
      setState(() {
        _notes = notes;
      });
    } catch (e) {
      print("❌ Error loading notes: $e");
    }
  }

  Future<void> addNoteDialog() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Note"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title")),
            TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: "Content")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final note = Note(
                id: "",
                title: titleController.text,
                content: contentController.text,
                timestamp: DateTime.now(),
              );
              await ApiService.addNote(note);
              Navigator.pop(context);
              loadNotes();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> editNoteDialog(Note note) async {
    final titleController = TextEditingController(text: note.title);
    final contentController = TextEditingController(text: note.content);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Note"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title")),
            TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: "Content")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final updatedNote = Note(
                id: note.id,
                title: titleController.text,
                content: contentController.text,
                timestamp: DateTime.now(),
              );
              await ApiService.updateNote(updatedNote);
              Navigator.pop(context);
              loadNotes();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Future<void> deleteNote(String id) async {
    await ApiService.deleteNote(id);
    loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Notes"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: loadNotes,
        child: ListView.builder(
          itemCount: _notes.length,
          itemBuilder: (context, index) {
            final note = _notes[index];
            return ListTile(
              title: Text(note.title),
              subtitle: Text(DateFormat.yMd().add_jm().format(note.timestamp)),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => deleteNote(note.id),
              ),
              onTap: () => editNoteDialog(note),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addNoteDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
