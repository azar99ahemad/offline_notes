import 'package:offline_notes/features/notes/domain/entities/note.dart';

class ConflictResolver {
  const ConflictResolver(Object object);

  /// Determines if two notes are in conflict
  bool isConflict(Note localNote, Note serverNote) {
    // Check if both notes have been modified since last sync
    final localModified = localNote.serverUpdatedAt == null || localNote.updatedAt.isAfter(localNote.serverUpdatedAt!);

    final serverModified = serverNote.updatedAt.isAfter(localNote.serverUpdatedAt ?? DateTime(1970));

    return localModified && serverModified;
  }

  /// Resolves conflict based on strategy
  Note resolveConflict(Note localNote, Note serverNote, ConflictResolutionStrategy strategy) {
    switch (strategy) {
      case ConflictResolutionStrategy.local:
        return localNote.copyWith(serverUpdatedAt: serverNote.updatedAt, version: serverNote.version + 1);

      case ConflictResolutionStrategy.remote:
        return serverNote.copyWith(serverUpdatedAt: serverNote.updatedAt, version: serverNote.version);

      case ConflictResolutionStrategy.merge:
        return _mergeNotes(localNote, serverNote);
    }
  }

  /// Manual merge strategy (user resolves)
  Note manualResolve(Note localNote, Note serverNote, Map<String, dynamic> choices) {
    final title = choices['title'] == 'local' ? localNote.title : serverNote.title;
    final body = choices['body'] == 'local' ? localNote.body : serverNote.body;

    return localNote.copyWith(title: title, body: body, serverUpdatedAt: serverNote.updatedAt, version: serverNote.version + 1);
  }

  Note _mergeNotes(Note local, Note server) {
    // Simple merge: keep newer changes per field
    // This could be more sophisticated in production
    final title = local.title != server.title ? (local.updatedAt.isAfter(server.updatedAt) ? local.title : server.title) : local.title;

    final body = local.body != server.body ? (local.updatedAt.isAfter(server.updatedAt) ? local.body : server.body) : local.body;

    return local.copyWith(title: title, body: body, serverUpdatedAt: server.updatedAt, version: server.version + 1);
  }
}

enum ConflictResolutionStrategy { local, remote, merge }
