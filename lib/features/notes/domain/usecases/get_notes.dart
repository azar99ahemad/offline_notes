import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class GetNotes implements UseCase<List<Note>, NoParams> {
  final NotesRepository _repository;

  GetNotes(this._repository);

  @override
  Future<Either<Failure, List<Note>>> call(NoParams params) {
    return _repository.getNotes();
  }
}
