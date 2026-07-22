import 'package:hive/hive.dart';

part 'sync_queue_item.g.dart';

@HiveType(typeId: 1)
class SyncQueueItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String operationType;

  @HiveField(2)
  final Map<String, dynamic> data;

  @HiveField(3)
  final String status;

  @HiveField(4)
  final int retryCount;

  @HiveField(5)
  final String? errorMessage;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime? completedAt;

  SyncQueueItem({required this.id, required this.operationType, required this.data, this.status = 'pending', this.retryCount = 0, this.errorMessage, required this.createdAt, this.completedAt});

  SyncQueueItem copyWith({String? id, String? operationType, Map<String, dynamic>? data, String? status, int? retryCount, String? errorMessage, DateTime? createdAt, DateTime? completedAt}) {
    return SyncQueueItem(id: id ?? this.id, operationType: operationType ?? this.operationType, data: data ?? this.data, status: status ?? this.status, retryCount: retryCount ?? this.retryCount, errorMessage: errorMessage ?? this.errorMessage, createdAt: createdAt ?? this.createdAt, completedAt: completedAt ?? this.completedAt);
  }
}
