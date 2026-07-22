import 'package:dartz/dartz.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/network/network_info.dart';
import 'package:offline_notes/core/services/queue_service.dart';
import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/core/utils/id_generator.dart';
import 'package:offline_notes/core/utils/logger.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_remote_data_source.dart';
import 'package:offline_notes/features/notes/data/models/note_model.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class NotesRepositoryImpl implements NotesRepository {
  final NotesLocalDataSource _localDataSource;
  final NotesRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;
  final QueueService _queueService;

  NotesRepositoryImpl({required NotesLocalDataSource localDataSource, required NotesRemoteDataSource remoteDataSource, required NetworkInfo networkInfo, required QueueService queueService}) : _localDataSource = localDataSource, _remoteDataSource = remoteDataSource, _networkInfo = networkInfo, _queueService = queueService;

  @override
  Future<Either<Failure, List<Note>>> getNotes() async {
    try {
      final localNotes = await _localDataSource.getNotes();
      final notes = localNotes.map((model) => model.toEntity()).toList();

      Logger.database('Retrieved ${notes.length} notes from local storage');
      return Right(notes);
    } catch (e) {
      Logger.error('Failed to get notes', e);
      return Left(CacheFailure('Failed to get notes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getLocalNotes() async {
    try {
      final localNotes = await _localDataSource.getNotes();
      final notes = localNotes.map((model) => model.toEntity()).toList();
      return Right(notes);
    } catch (e) {
      Logger.error('Failed to get local notes', e);
      return Left(CacheFailure('Failed to get local notes: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Note>>> getNotesFromServer() async {
    try {
      final serverNotes = await _remoteDataSource.getNotes();
      final notes = serverNotes.map((model) => model.toEntity()).toList();
      return Right(notes);
    } catch (e) {
      Logger.error('Failed to get notes from server', e);
      return Left(ServerFailure('Failed to get notes from server: $e'));
    }
  }

  @override
  Future<Either<Failure, Note>> createNote(Note note) async {
    try {
      final noteModel = NoteModel.fromEntity(note);
      await _localDataSource.saveNote(noteModel);

      // Add to sync queue if online
      if (await _networkInfo.isConnected) {
        try {
          final createdNote = await _remoteDataSource.createNote(noteModel);
          await _localDataSource.saveNote(createdNote);
          Logger.info('Note created and synced: ${note.id}');
          return Right(createdNote.toEntity());
        } catch (e) {
          // Failed to sync, queue for later
          await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'create', data: note.toJson(), createdAt: DateTime.now()));
          Logger.warning('Note created offline, queued for sync: ${note.id}');
          return Right(note);
        }
      } else {
        // Offline, queue for later
        await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'create', data: note.toJson(), createdAt: DateTime.now()));
        Logger.info('Note created offline: ${note.id}');
        return Right(note);
      }
    } catch (e) {
      Logger.error('Failed to create note', e);
      return Left(CacheFailure('Failed to create note: $e'));
    }
  }

  @override
  Future<Either<Failure, Note>> updateNote(Note note) async {
    try {
      final noteModel = NoteModel.fromEntity(note);
      await _localDataSource.saveNote(noteModel);

      if (await _networkInfo.isConnected) {
        try {
          final updatedNote = await _remoteDataSource.updateNote(noteModel);
          await _localDataSource.saveNote(updatedNote);
          Logger.info('Note updated and synced: ${note.id}');
          return Right(updatedNote.toEntity());
        } catch (e) {
          await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'update', data: note.toJson(), createdAt: DateTime.now()));
          Logger.warning('Note updated offline, queued for sync: ${note.id}');
          return Right(note);
        }
      } else {
        await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'update', data: note.toJson(), createdAt: DateTime.now()));
        Logger.info('Note updated offline: ${note.id}');
        return Right(note);
      }
    } catch (e) {
      Logger.error('Failed to update note', e);
      return Left(CacheFailure('Failed to update note: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNote(String id) async {
    try {
      await _localDataSource.deleteNote(id);

      if (await _networkInfo.isConnected) {
        try {
          await _remoteDataSource.deleteNote(id);
          Logger.info('Note deleted and synced: $id');
          return const Right(null);
        } catch (e) {
          await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'delete', data: {'id': id}, createdAt: DateTime.now()));
          Logger.warning('Note deleted offline, queued for sync: $id');
          return const Right(null);
        }
      } else {
        await _queueService.addToQueue(SyncQueueItem(id: IdGenerator.generate(), operationType: 'delete', data: {'id': id}, createdAt: DateTime.now()));
        Logger.info('Note deleted offline: $id');
        return const Right(null);
      }
    } catch (e) {
      Logger.error('Failed to delete note', e);
      return Left(CacheFailure('Failed to delete note: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveNoteLocally(Note note) async {
    try {
      await _localDataSource.saveNote(NoteModel.fromEntity(note));
      return const Right(null);
    } catch (e) {
      Logger.error('Failed to save note locally', e);
      return Left(CacheFailure('Failed to save note locally: $e'));
    }
  }

  @override
  Future<Either<Failure, Note>> createNoteOnServer(Note note) async {
    try {
      final created = await _remoteDataSource.createNote(NoteModel.fromEntity(note));
      return Right(created.toEntity());
    } catch (e) {
      Logger.error('Failed to create note on server', e);
      return Left(ServerFailure('Failed to create note on server: $e'));
    }
  }

  @override
  Future<Either<Failure, Note>> updateNoteOnServer(Note note) async {
    try {
      final updated = await _remoteDataSource.updateNote(NoteModel.fromEntity(note));
      return Right(updated.toEntity());
    } catch (e) {
      Logger.error('Failed to update note on server', e);
      return Left(ServerFailure('Failed to update note on server: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNoteOnServer(String id) async {
    try {
      await _remoteDataSource.deleteNote(id);
      return const Right(null);
    } catch (e) {
      Logger.error('Failed to delete note on server', e);
      return Left(ServerFailure('Failed to delete note on server: $e'));
    }
  }
}
