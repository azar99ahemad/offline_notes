import 'package:hive/hive.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
part 'note_model.g.dart';

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final DateTime updatedAt;

  @HiveField(5)
  final DateTime? serverUpdatedAt;

  @HiveField(6)
  final bool isDeleted;

  @HiveField(7)
  final String syncStatus;

  @HiveField(8)
  final int version;

  NoteModel({required this.id, required this.title, required this.body, required this.createdAt, required this.updatedAt, this.serverUpdatedAt, this.isDeleted = false, this.syncStatus = 'synced', this.version = 1});

  factory NoteModel.fromEntity(Note note) {
    return NoteModel(id: note.id, title: note.title, body: note.body, createdAt: note.createdAt, updatedAt: note.updatedAt, serverUpdatedAt: note.serverUpdatedAt, isDeleted: note.isDeleted, syncStatus: note.syncStatus.toString().split('.').last, version: note.version);
  }

  Note toEntity() {
    return Note(id: id, title: title, body: body, createdAt: createdAt, updatedAt: updatedAt, serverUpdatedAt: serverUpdatedAt, isDeleted: isDeleted, syncStatus: _parseSyncStatus(syncStatus), version: version);
  }

  NoteModel copyWith({String? id, String? title, String? body, DateTime? createdAt, DateTime? updatedAt, DateTime? serverUpdatedAt, bool? isDeleted, String? syncStatus, int? version}) {
    return NoteModel(id: id ?? this.id, title: title ?? this.title, body: body ?? this.body, createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt, serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt, isDeleted: isDeleted ?? this.isDeleted, syncStatus: syncStatus ?? this.syncStatus, version: version ?? this.version);
  }

  SyncStatus _parseSyncStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return SyncStatus.pending;
      case 'conflict':
        return SyncStatus.conflict;
      case 'syncing':
        return SyncStatus.syncing;
      case 'offline':
        return SyncStatus.offline;
      case 'error':
        return SyncStatus.error;
      default:
        return SyncStatus.synced;
    }
  }
}
