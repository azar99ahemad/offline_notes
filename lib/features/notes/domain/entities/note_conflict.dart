import 'package:equatable/equatable.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';

class NoteConflict extends Equatable {
  final Note localVersion;
  final Note serverVersion;
  final DateTime detectedAt;
  final bool resolved;

  const NoteConflict({required this.localVersion, required this.serverVersion, required this.detectedAt, this.resolved = false});

  NoteConflict copyWith({Note? localVersion, Note? serverVersion, DateTime? detectedAt, bool? resolved}) {
    return NoteConflict(localVersion: localVersion ?? this.localVersion, serverVersion: serverVersion ?? this.serverVersion, detectedAt: detectedAt ?? this.detectedAt, resolved: resolved ?? this.resolved);
  }

  Map<String, dynamic> toJson() {
    return {'localVersion': localVersion.toJson(), 'serverVersion': serverVersion.toJson(), 'detectedAt': detectedAt.toIso8601String(), 'resolved': resolved};
  }

  factory NoteConflict.fromJson(Map<String, dynamic> json) {
    return NoteConflict(localVersion: Note.fromJson(json['localVersion'] as Map<String, dynamic>), serverVersion: Note.fromJson(json['serverVersion'] as Map<String, dynamic>), detectedAt: DateTime.parse(json['detectedAt'] as String), resolved: json['resolved'] as bool? ?? false);
  }

  @override
  List<Object?> get props => [localVersion, serverVersion, detectedAt, resolved];
}
