import 'package:hive_flutter/hive_flutter.dart';
import 'package:offline_notes/core/constants/app_constants.dart';
import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/core/utils/logger.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:offline_notes/features/notes/data/models/note_model.dart';

class NotesLocalDataSourceImpl implements NotesLocalDataSource {
  late Box<NoteModel> _notesBox;

  NotesLocalDataSourceImpl() {
    _initialize();
  }

  Future<void> _initialize() async {
    _notesBox = Hive.box<NoteModel>(AppConstants.notesBox);
  }

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      final notes = _notesBox.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      Logger.database('Loaded ${notes.length} notes from local storage');
      return notes;
    } catch (e) {
      Logger.error('Failed to get notes from local storage', e);
      rethrow;
    }
  }

  @override
  Future<NoteModel?> getNote(String id) async {
    try {
      return _notesBox.get(id);
    } catch (e) {
      Logger.error('Failed to get note from local storage: $id', e);
      rethrow;
    }
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    try {
      await _notesBox.put(note.id, note);
      Logger.database('Saved note to local storage: ${note.id}');
    } catch (e) {
      Logger.error('Failed to save note to local storage: ${note.id}', e);
      rethrow;
    }
  }

  @override
  Future<void> saveNotes(List<NoteModel> notes) async {
    try {
      final batch = _notesBox.toMap();
      for (final note in notes) {
        batch[note.id] = note;
      }
      await _notesBox.putAll(batch);
      Logger.database('Saved ${notes.length} notes to local storage');
    } catch (e) {
      Logger.error('Failed to save notes to local storage', e);
      rethrow;
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await _notesBox.delete(id);
      Logger.database('Deleted note from local storage: $id');
    } catch (e) {
      Logger.error('Failed to delete note from local storage: $id', e);
      rethrow;
    }
  }

  @override
  Future<void> updateSyncStatus(String id, SyncStatus status) async {
    try {
      final note = _notesBox.get(id);
      if (note != null) {
        final updated = note.copyWith(syncStatus: status.toString().split('.').last);
        await _notesBox.put(id, updated);
        Logger.database('Updated sync status for note: $id -> $status');
      }
    } catch (e) {
      Logger.error('Failed to update sync status: $id', e);
      rethrow;
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _notesBox.clear();
      Logger.database('Cleared all notes from local storage');
    } catch (e) {
      Logger.error('Failed to clear notes from local storage', e);
      rethrow;
    }
  }
}
