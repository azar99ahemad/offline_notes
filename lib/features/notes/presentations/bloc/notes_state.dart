part of 'notes_bloc.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

class NotesInitial extends NotesState {}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  final List<Note> notes;

  const NotesLoaded({this.notes = const []});

  NotesLoaded copyWith({List<Note>? notes}) {
    return NotesLoaded(notes: notes ?? this.notes);
  }

  @override
  List<Object?> get props => [notes];
}

class NotesError extends NotesState {
  final String message;

  const NotesError({required this.message});

  @override
  List<Object?> get props => [message];
}

class NoteCreated extends NotesState {
  final Note note;

  const NoteCreated({required this.note});

  @override
  List<Object?> get props => [note];
}

class NoteUpdated extends NotesState {
  final Note note;

  const NoteUpdated({required this.note});

  @override
  List<Object?> get props => [note];
}

class NoteDeleted extends NotesState {
  const NoteDeleted();
}

class NotesSyncInProgress extends NotesState {
  const NotesSyncInProgress();
}

class NotesSyncCompleted extends NotesState {
  const NotesSyncCompleted();
}

class ConflictResolved extends NotesState {
  final Note note;

  const ConflictResolved({required this.note});

  @override
  List<Object?> get props => [note];
}

class ConflictDetected extends NotesState {
  final Map<String, dynamic> conflictData;

  const ConflictDetected({required this.conflictData});

  @override
  List<Object?> get props => [conflictData];
}
