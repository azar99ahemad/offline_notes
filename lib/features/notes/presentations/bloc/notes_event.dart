part of 'notes_bloc.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotesRequested extends NotesEvent {}

class CreateNoteRequested extends NotesEvent {
  final String title;
  final String body;

  const CreateNoteRequested({required this.title, required this.body});

  @override
  List<Object?> get props => [title, body];
}

class UpdateNoteRequested extends NotesEvent {
  final Note note;
  final String title;
  final String body;

  const UpdateNoteRequested({required this.note, required this.title, required this.body});

  @override
  List<Object?> get props => [note, title, body];
}

class DeleteNoteRequested extends NotesEvent {
  final String id;

  const DeleteNoteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class SyncNotesRequested extends NotesEvent {}

class ResolveConflictRequested extends NotesEvent {
  final Note note;
  final Map<String, dynamic> resolution;

  const ResolveConflictRequested({required this.note, required this.resolution});

  @override
  List<Object?> get props => [note, resolution];
}

class UpdateNoteSyncStatus extends NotesEvent {
  final String noteId;
  final SyncStatus status;

  const UpdateNoteSyncStatus({required this.noteId, required this.status});

  @override
  List<Object?> get props => [noteId, status];
}
