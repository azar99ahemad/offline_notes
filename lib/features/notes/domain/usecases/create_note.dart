import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/core/utils/id_generator.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class CreateNote implements UseCase<Note, CreateNoteParams> {
  final NotesRepository _repository;

  CreateNote(this._repository);

  @override
  Future<Either<Failure, Note>> call(CreateNoteParams params) {
    final note = Note(id: IdGenerator.generate(), title: params.title.trim(), body: params.body.trim(), createdAt: DateTime.now(), updatedAt: DateTime.now(), syncStatus: SyncStatus.pending);
    return _repository.createNote(note);
  }
}

class CreateNoteParams {
  final String title;
  final String body;

  CreateNoteParams({required this.title, required this.body});
}
