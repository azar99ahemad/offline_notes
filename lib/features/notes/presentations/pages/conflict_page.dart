import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/presentations/bloc/notes_bloc.dart';

class ConflictPage extends StatefulWidget {
  final String conflictId;

  const ConflictPage({Key? key, required this.conflictId}) : super(key: key);

  @override
  State<ConflictPage> createState() => _ConflictPageState();
}

class _ConflictPageState extends State<ConflictPage> {
  Note? _localNote;
  Note? _serverNote;
  String? _selectedResolution;

  @override
  void initState() {
    super.initState();
    _loadConflictData();
  }

  void _loadConflictData() {
    // In a real app, you'd load from a conflict store
    // For now, just navigate back if not found
    final state = context.read<NotesBloc>().state;
    if (state is ConflictDetected) {
      final data = state.conflictData;
      _localNote = data['local'] as Note?;
      _serverNote = data['server'] as Note?;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_localNote == null || _serverNote == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Conflict Resolution')),
        body: const Center(child: Text('Conflict data not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resolve Conflict'),
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _selectedResolution != null ? _resolveConflict : null)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('A conflict was detected while syncing this note.', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            const Text('Choose which version to keep:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildVersionCard(title: 'Local Version', note: _localNote!, isSelected: _selectedResolution == 'local', onTap: () => setState(() => _selectedResolution = 'local')),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildVersionCard(title: 'Server Version', note: _serverNote!, isSelected: _selectedResolution == 'remote', onTap: () => setState(() => _selectedResolution = 'remote')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildMergeOption(),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionCard({required String title, required Note note, required bool isSelected, required VoidCallback onTap}) {
    return Card(
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
                  if (isSelected) Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                note.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(note.body, style: const TextStyle(fontSize: 14), maxLines: 5, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text('Last updated: ${_formatDate(note.updatedAt)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMergeOption() {
    return Card(
      child: ListTile(
        leading: Radio<String>(value: 'merge', groupValue: _selectedResolution, onChanged: (value) => setState(() => _selectedResolution = value)),
        title: const Text('Merge Changes'),
        subtitle: const Text('Keep the best of both versions'),
        trailing: _selectedResolution == 'merge' ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
        onTap: () => setState(() => _selectedResolution = 'merge'),
      ),
    );
  }

  void _resolveConflict() {
    if (_selectedResolution == null) return;

    final resolution = {'strategy': _selectedResolution, 'local': _localNote!.toJson(), 'server': _serverNote!.toJson()};

    // In a real app, you'd resolve the conflict here
    context.read<NotesBloc>().add(ResolveConflictRequested(note: _localNote!, resolution: resolution));

    Navigator.pop(context);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
