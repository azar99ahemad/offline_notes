import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class UpdateNote implements UseCase<Note, UpdateNoteParams> {
  final NotesRepository _repository;

  UpdateNote(this._repository);

  @override
  Future<Either<Failure, Note>> call(UpdateNoteParams params) {
    final updatedNote = params.note.copyWith(title: params.title.trim(), body: params.body.trim(), updatedAt: DateTime.now(), syncStatus: SyncStatus.pending);
    return _repository.updateNote(updatedNote);
  }
}

class UpdateNoteParams {
  final Note note;
  final String title;
  final String body;

  UpdateNoteParams({required this.note, required this.title, required this.body});
}
