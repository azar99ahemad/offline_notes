import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:offline_notes/core/errors/failures.dart';
import 'package:offline_notes/core/usecases/usescases.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/usecases/create_note.dart';
import 'package:offline_notes/features/notes/domain/usecases/delete_note.dart';
import 'package:offline_notes/features/notes/domain/usecases/get_notes.dart';
import 'package:offline_notes/features/notes/domain/usecases/resolve_conflict.dart';
import 'package:offline_notes/features/notes/domain/usecases/sync_notes.dart';
import 'package:offline_notes/features/notes/domain/usecases/update_note.dart';
part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final GetNotes _getNotes;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;
  final SyncNotes _syncNotes;
  final ResolveConflict _resolveConflict;

  NotesBloc({required GetNotes getNotes, required CreateNote createNote, required UpdateNote updateNote, required DeleteNote deleteNote, required SyncNotes syncNotes, required ResolveConflict resolveConflict}) : _getNotes = getNotes, _createNote = createNote, _updateNote = updateNote, _deleteNote = deleteNote, _syncNotes = syncNotes, _resolveConflict = resolveConflict, super(NotesInitial()) {
    on<LoadNotesRequested>(_onLoadNotesRequested);
    on<CreateNoteRequested>(_onCreateNoteRequested);
    on<UpdateNoteRequested>(_onUpdateNoteRequested);
    on<DeleteNoteRequested>(_onDeleteNoteRequested);
    on<SyncNotesRequested>(_onSyncNotesRequested);
    on<ResolveConflictRequested>(_onResolveConflictRequested);
    on<UpdateNoteSyncStatus>(_onUpdateNoteSyncStatus);
  }

  Future<void> _onLoadNotesRequested(LoadNotesRequested event, Emitter<NotesState> emit) async {
    emit(const NotesLoading());

    final result = await _getNotes(NoParams());

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (notes) => emit(NotesLoaded(notes: notes)));
  }

  Future<void> _onCreateNoteRequested(CreateNoteRequested event, Emitter<NotesState> emit) async {
    emit(const NotesLoading());

    final result = await _createNote(CreateNoteParams(title: event.title, body: event.body));

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (note) {
      add(LoadNotesRequested());
      emit(NoteCreated(note: note));
    });
  }

  Future<void> _onUpdateNoteRequested(UpdateNoteRequested event, Emitter<NotesState> emit) async {
    emit(const NotesLoading());

    final result = await _updateNote(UpdateNoteParams(note: event.note, title: event.title, body: event.body));

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (note) {
      add(LoadNotesRequested());
      emit(NoteUpdated(note: note));
    });
  }

  Future<void> _onDeleteNoteRequested(DeleteNoteRequested event, Emitter<NotesState> emit) async {
    final result = await _deleteNote(DeleteNoteParams(event.id));

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (_) {
      add(LoadNotesRequested());
      emit(const NoteDeleted());
    });
  }

  Future<void> _onSyncNotesRequested(SyncNotesRequested event, Emitter<NotesState> emit) async {
    emit(const NotesSyncInProgress());

    final result = await _syncNotes(NoParams());

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (_) {
      add(LoadNotesRequested());
      emit(const NotesSyncCompleted());
    });
  }

  Future<void> _onResolveConflictRequested(ResolveConflictRequested event, Emitter<NotesState> emit) async {
    final result = await _resolveConflict(ResolveConflictParams(note: event.note, resolution: event.resolution));

    result.fold((failure) => emit(NotesError(message: _mapFailureToMessage(failure))), (note) {
      add(LoadNotesRequested());
      emit(ConflictResolved(note: note));
    });
  }

  Future<void> _onUpdateNoteSyncStatus(UpdateNoteSyncStatus event, Emitter<NotesState> emit) async {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      final updatedNotes = currentState.notes.map((note) {
        if (note.id == event.noteId) {
          return note?.copyWith(syncStatus: event.status);
        }
        return note;
      }).toList();

      emit(currentState.copyWith(notes: updatedNotes));
    }
  }

  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return 'Server error: ${failure.message}';
    } else if (failure is NetworkFailure) {
      return 'Network error: ${failure.message}';
    } else if (failure is CacheFailure) {
      return 'Storage error: ${failure.message}';
    } else if (failure is ConflictFailure) {
      return 'Conflict detected: ${failure.message}';
    } else if (failure is SyncFailure) {
      return 'Sync error: ${failure.message}';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}
