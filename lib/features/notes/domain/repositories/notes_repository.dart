import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';

abstract class NotesRepository {
  // Local operations
  Future<Either<Failure, List<Note>>> getNotes();
  Future<Either<Failure, List<Note>>> getLocalNotes();
  Future<Either<Failure, void>> saveNoteLocally(Note note);

  // Remote operations
  Future<Either<Failure, List<Note>>> getNotesFromServer();
  Future<Either<Failure, Note>> createNoteOnServer(Note note);
  Future<Either<Failure, Note>> updateNoteOnServer(Note note);
  Future<Either<Failure, void>> deleteNoteOnServer(String id);

  // Combined operations
  Future<Either<Failure, Note>> createNote(Note note);
  Future<Either<Failure, Note>> updateNote(Note note);
  Future<Either<Failure, void>> deleteNote(String id);
}
