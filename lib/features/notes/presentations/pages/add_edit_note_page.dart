import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/presentations/bloc/notes_bloc.dart';
import 'package:offline_notes/features/notes/presentations/widgets/note_sync_indicator.dart';

class AddEditNotePage extends StatefulWidget {
  final String? noteId;

  const AddEditNotePage({Key? key, this.noteId}) : super(key: key);

  @override
  State<AddEditNotePage> createState() => _AddEditNotePageState();
}

class _AddEditNotePageState extends State<AddEditNotePage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  Note? _existingNote;

  @override
  void initState() {
    super.initState();
    _loadNoteIfEditing();
  }

  void _loadNoteIfEditing() {
    if (widget.noteId != null) {
      final state = context.read<NotesBloc>().state;
      if (state is NotesLoaded) {
        _existingNote = state.notes.firstWhere((note) => note.id == widget.noteId, orElse: () => null);
        if (_existingNote != null) {
          _titleController.text = _existingNote!.title;
          _bodyController.text = _existingNote!.body;
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.noteId != null;
  bool get _canSave => _titleController.text.trim().isNotEmpty;

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (!_canSave) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a title'), backgroundColor: Colors.red));
      return;
    }

    if (_isEditing && _existingNote != null) {
      context.read<NotesBloc>().add(UpdateNoteRequested(note: _existingNote!, title: title, body: body));
    } else {
      context.read<NotesBloc>().add(CreateNoteRequested(title: title, body: body));
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  void _showDiscardConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Are you sure you want to discard your changes?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep Editing')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_titleController.text.isNotEmpty || _bodyController.text.isNotEmpty) {
          _showDiscardConfirmation();
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Note' : 'New Note'),
          actions: [
            if (_isEditing) const NoteSyncIndicator(),
            IconButton(icon: const Icon(Icons.save), onPressed: _canSave ? _saveNote : null),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                ),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                maxLines: 1,
                autofocus: true,
              ),
              const Divider(),
              Expanded(
                child: TextField(
                  controller: _bodyController,
                  decoration: const InputDecoration(hintText: 'Start writing...', border: InputBorder.none, contentPadding: EdgeInsets.zero),
                  style: const TextStyle(fontSize: 16, height: 1.6),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(onPressed: _saveNote, child: const Icon(Icons.save)),
      ),
    );
  }
}
