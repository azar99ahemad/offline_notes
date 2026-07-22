import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class ResolveConflict implements UseCase<Note, ResolveConflictParams> {
  final NotesRepository _repository;

  ResolveConflict(this._repository);

  @override
  Future<Either<Failure, Note>> call(ResolveConflictParams params) {
    // In a real implementation, this would resolve the conflict
    // and update the note accordingly
    final resolved = params.note.copyWith(syncStatus: SyncStatus.synced, updatedAt: DateTime.now());
    return _repository.updateNote(resolved);
  }
}

class ResolveConflictParams {
  final Note note;
  final Map<String, dynamic> resolution;

  ResolveConflictParams({required this.note, required this.resolution});
}
