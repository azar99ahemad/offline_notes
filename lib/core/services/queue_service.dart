import 'package:hive_flutter/hive_flutter.dart';
import 'package:offline_notes/core/constants/app_constants.dart';
import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/core/utils/logger.dart';

class QueueService {
  late Box<SyncQueueItem> _queueBox;

  QueueService() {
    _initialize();
  }

  Future<void> _initialize() async {
    _queueBox = Hive.box<SyncQueueItem>(AppConstants.syncQueueBox);
  }

  Future<String> addToQueue(SyncQueueItem item) async {
    try {
      await _queueBox.put(item.id, item);
      Logger.debug('Added to queue: ${item.id} - ${item.operationType}');
      return item.id;
    } catch (e) {
      Logger.error('Failed to add to queue', e);
      rethrow;
    }
  }

  Future<List<SyncQueueItem>> getPendingOperations() async {
    try {
      return _queueBox.values.where((item) => item.status == QueueStatus.pending).toList();
    } catch (e) {
      Logger.error('Failed to get pending operations', e);
      return [];
    }
  }

  Future<void> markAsCompleted(String id) async {
    try {
      final item = _queueBox.get(id);
      if (item != null) {
        final updated = item.copyWith(status: QueueStatus.completed, completedAt: DateTime.now());
        await _queueBox.put(id, updated);
        Logger.debug('Queue item completed: $id');
      }
    } catch (e) {
      Logger.error('Failed to mark as completed', e);
    }
  }

  Future<void> markAsFailed(String id, String errorMessage) async {
    try {
      final item = _queueBox.get(id);
      if (item != null) {
        final updated = item.copyWith(status: QueueStatus.failed, errorMessage: errorMessage, retryCount: item.retryCount + 1);
        await _queueBox.put(id, updated);
        Logger.error('Queue item failed: $id', errorMessage);
      }
    } catch (e) {
      Logger.error('Failed to mark as failed', e);
    }
  }

  Future<void> retryFailedOperations() async {
    try {
      final failedItems = _queueBox.values.where((item) => item.status == QueueStatus.failed && item.retryCount < AppConstants.maxRetryAttempts).toList();

      for (final item in failedItems) {
        final retried = item.copyWith(status: QueueStatus.pending, retryCount: item.retryCount + 1);
        await _queueBox.put(item.id, retried);
        Logger.debug('Retrying queue item: ${item.id}');
      }
    } catch (e) {
      Logger.error('Failed to retry operations', e);
    }
  }

  Future<void> clearCompletedOperations() async {
    try {
      final completedIds = _queueBox.values.where((item) => item.status == QueueStatus.completed).map((item) => item.id).toList();

      for (final id in completedIds) {
        await _queueBox.delete(id);
        Logger.debug('Cleared queue item: $id');
      }
    } catch (e) {
      Logger.error('Failed to clear completed operations', e);
    }
  }

  Future<SyncQueueItem?> getQueueItem(String id) async {
    try {
      return _queueBox.get(id);
    } catch (e) {
      Logger.error('Failed to get queue item', e);
      return null;
    }
  }
}
