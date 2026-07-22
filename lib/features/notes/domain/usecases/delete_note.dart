import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class DeleteNote implements UseCase<void, DeleteNoteParams> {
  final NotesRepository _repository;

  DeleteNote(this._repository);

  @override
  Future<Either<Failure, void>> call(DeleteNoteParams params) {
    return _repository.deleteNote(params.id);
  }
}

class DeleteNoteParams {
  final String id;

  DeleteNoteParams(this.id);
}
