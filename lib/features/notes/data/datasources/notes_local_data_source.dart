import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/features/notes/data/models/note_model.dart';

abstract class NotesLocalDataSource {
  Future<List<NoteModel>> getNotes();
  Future<NoteModel?> getNote(String id);
  Future<void> saveNote(NoteModel note);
  Future<void> saveNotes(List<NoteModel> notes);
  Future<void> deleteNote(String id);
  Future<void> updateSyncStatus(String id, SyncStatus status);
  Future<void> clearAll();
}
