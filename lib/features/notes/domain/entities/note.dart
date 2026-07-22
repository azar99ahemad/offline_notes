import 'package:equatable/equatable.dart';

class Note extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? serverUpdatedAt;
  final bool isDeleted;
  final SyncStatus syncStatus;
  final int version;

  const Note({required this.id, required this.title, required this.body, required this.createdAt, required this.updatedAt, this.serverUpdatedAt, this.isDeleted = false, this.syncStatus = SyncStatus.synced, this.version = 1});

  Note copyWith({String? id, String? title, String? body, DateTime? createdAt, DateTime? updatedAt, DateTime? serverUpdatedAt, bool? isDeleted, SyncStatus? syncStatus, int? version}) {
    return Note(id: id ?? this.id, title: title ?? this.title, body: body ?? this.body, createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt, serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt, isDeleted: isDeleted ?? this.isDeleted, syncStatus: syncStatus ?? this.syncStatus, version: version ?? this.version);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'body': body, 'createdAt': createdAt.toIso8601String(), 'updatedAt': updatedAt.toIso8601String(), 'serverUpdatedAt': serverUpdatedAt?.toIso8601String(), 'isDeleted': isDeleted, 'syncStatus': syncStatus.toString().split('.').last, 'version': version};
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(id: json['id'] as String, title: json['title'] as String, body: json['body'] as String, createdAt: DateTime.parse(json['createdAt'] as String), updatedAt: DateTime.parse(json['updatedAt'] as String), serverUpdatedAt: json['serverUpdatedAt'] != null ? DateTime.parse(json['serverUpdatedAt'] as String) : null, isDeleted: json['isDeleted'] as bool? ?? false, syncStatus: _parseSyncStatus(json['syncStatus'] as String? ?? 'synced'), version: json['version'] as int? ?? 1);
  }

  static SyncStatus _parseSyncStatus(String status) {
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

  @override
  List<Object?> get props => [id, title, body, createdAt, updatedAt, serverUpdatedAt, isDeleted, syncStatus, version];
}

enum SyncStatus { synced, pending, syncing, conflict, offline, error }
