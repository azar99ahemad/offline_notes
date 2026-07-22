import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/presentations/bloc/notes_bloc.dart';
import 'package:offline_notes/features/notes/presentations/widgets/note_card.dart';
import 'package:offline_notes/features/notes/presentations/widgets/sync_status_indicator.dart';
import 'package:offline_notes/routes/app_router.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({Key? key}) : super(key: key);

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: BlocBuilder<NotesBloc, NotesState>(
        builder: (context, state) {
          if (state is NotesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NotesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
                  const SizedBox(height: 16),
                  Text(state.message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: () => _refreshNotes(context), child: const Text('Retry')),
                ],
              ),
            );
          }

          if (state is NotesLoaded) {
            final filteredNotes = _filterNotes(state.notes);

            if (filteredNotes.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () => _refreshNotes(context),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  final note = filteredNotes[index];
                  return NoteCard(note: note, onTap: () => _navigateToEditNote(context, note.id), onDelete: () => _showDeleteConfirmation(context, note.id));
                },
              ),
            );
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _navigateToCreateNote(context), icon: const Icon(Icons.add), label: const Text('Add Note')),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('My Notes'),
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => _syncNotes(context)),
        const SyncStatusIndicator(),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search notes...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light ? Colors.grey.shade100 : Colors.grey.shade800,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_add, size: 64, color: Theme.of(context).colorScheme.primary.withOpacity(0.4)),
          const SizedBox(height: 16),
          const Text('No notes yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(_searchQuery.isNotEmpty ? 'Try adjusting your search' : 'Tap the + button to create your first note', style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  List<Note> _filterNotes(List<Note> notes) {
    if (_searchQuery.isEmpty) return notes;

    return notes.where((note) {
      final title = note.title.toLowerCase();
      final body = note.body.toLowerCase();
      return title.contains(_searchQuery) || body.contains(_searchQuery);
    }).toList();
  }

  void _navigateToCreateNote(BuildContext context) {
    Navigator.pushNamed(context, AppRouter.addEditNote);
  }

  void _navigateToEditNote(BuildContext context, String noteId) {
    Navigator.pushNamed(context, AppRouter.addEditNote, arguments: {'noteId': noteId});
  }

  void _showDeleteConfirmation(BuildContext context, String noteId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<NotesBloc>().add(DeleteNoteRequested(noteId));
            },
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshNotes(BuildContext context) async {
    context.read<NotesBloc>().add(LoadNotesRequested());
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _syncNotes(BuildContext context) {
    context.read<NotesBloc>().add(SyncNotesRequested());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Syncing notes...'), duration: Duration(seconds: 2)));
  }
}
