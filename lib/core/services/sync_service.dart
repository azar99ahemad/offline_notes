import 'dart:async';

import 'package:offline_notes/core/network/connectivity_service.dart';
import 'package:offline_notes/core/services/conflict_resolver.dart';
import 'package:offline_notes/core/services/queue_service.dart';
import 'package:offline_notes/core/utils/logger.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';
import 'package:offline_notes/features/notes/domain/entities/note_conflict.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';

class SyncService {
  final NotesRepository _repository;
  final ConnectivityService _connectivityService;
  final QueueService _queueService;
  final ConflictResolver _conflictResolver;

  final StreamController<SyncStatus> _statusController = StreamController<SyncStatus>.broadcast();

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus _currentStatus = SyncStatus.idle;

  Timer? _syncTimer;
  bool _isSyncing = false;

  SyncService({required NotesRepository repository, required ConnectivityService connectivityService, required QueueService queueService, required ConflictResolver conflictResolver}) : _repository = repository, _connectivityService = connectivityService, _queueService = queueService, _conflictResolver = conflictResolver;

  Future<void> initialize() async {
    _statusController.add(SyncStatus.idle);

    // Start periodic sync if online
    if (_connectivityService.isConnected) {
      _startPeriodicSync();
    }

    _connectivityService.connectivityStream.listen((isConnected) {
      if (isConnected) {
        _startPeriodicSync();
        triggerSync();
      } else {
        _stopPeriodicSync();
      }
    });
  }

  void _startPeriodicSync() {
    _stopPeriodicSync();
    _syncTimer = Timer.periodic(const Duration(minutes: 15), (_) => triggerSync());
  }

  void _stopPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  Future<void> triggerSync() async {
    if (_isSyncing) {
      Logger.debug('Sync already in progress');
      return;
    }

    if (!_connectivityService.isConnected) {
      Logger.debug('Device is offline, skipping sync');
      _statusController.add(SyncStatus.offline);
      return;
    }

    try {
      _isSyncing = true;
      _statusController.add(SyncStatus.syncing);

      await _performSync();

      _statusController.add(SyncStatus.synced);
      Logger.info('Sync completed successfully');
    } catch (error, stackTrace) {
      Logger.error('Sync failed', error, stackTrace);
      _statusController.add(SyncStatus.error);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _performSync() async {
    // Step 1: Retry failed operations
    await _queueService.retryFailedOperations();

    // Step 2: Process pending operations
    final pendingOperations = await _queueService.getPendingOperations();

    for (final operation in pendingOperations) {
      try {
        await _processOperation(operation);
        await _queueService.markAsCompleted(operation.id);
      } catch (error) {
        await _queueService.markAsFailed(operation.id, error.toString());
      }
    }

    // Step 3: Pull latest changes from server
    final serverNotes = await _repository.getNotesFromServer();

    // Step 4: Detect and resolve conflicts
    await _detectAndResolveConflicts(serverNotes);

    // Step 5: Update local with server changes
    await _updateLocalWithServerChanges(serverNotes);

    // Step 6: Clean up completed operations
    await _queueService.clearCompletedOperations();
  }

  Future<void> _processOperation(SyncQueueItem operation) async {
    switch (operation.operationType) {
      case OperationType.create:
        await _repository.createNoteOnServer(operation.data);
        break;

      case OperationType.update:
        await _repository.updateNoteOnServer(operation.data);
        break;

      case OperationType.delete:
        final noteId = operation.data['id'] as String;
        await _repository.deleteNoteOnServer(noteId);
        break;
    }
  }

  Future<void> _detectAndResolveConflicts(List<Note> serverNotes) async {
    final localNotes = await _repository.getLocalNotes();

    for (final serverNote in serverNotes) {
      final localNote = localNotes.cast<Note?>().firstWhere((note) => note?.id == serverNote.id, orElse: () => null);

      if (localNote != null && _conflictResolver.isConflict(localNote, serverNote)) {
        // Store conflict for manual resolution
        final conflict = NoteConflict(localVersion: localNote, serverVersion: serverNote, detectedAt: DateTime.now());

        // Here you'd typically notify the user or store the conflict
        // For now, we'll use remote as default
        final resolved = _conflictResolver.resolveConflict(localNote, serverNote, ConflictResolutionStrategy.remote);

        await _repository.saveNoteLocally(resolved);

        Logger.warning('Conflict resolved for note: ${localNote.id}');
      }
    }
  }

  Future<void> _updateLocalWithServerChanges(List<Note> serverNotes) async {
    final localNotes = await _repository.getLocalNotes();

    for (final serverNote in serverNotes) {
      final existingLocal = localNotes.cast<Note?>().firstWhere((note) => note?.id == serverNote.id, orElse: () => null);

      if (existingLocal == null) {
        // New note from server
        await _repository.saveNoteLocally(serverNote);
      } else if (existingLocal.updatedAt.isBefore(serverNote.updatedAt)) {
        // Server has newer version
        await _repository.saveNoteLocally(serverNote.copyWith(syncStatus: SyncStatus.synced));
      }
    }
  }

  void dispose() {
    _stopPeriodicSync();
    _statusController.close();
  }
}

enum SyncStatus { idle, syncing, synced, offline, error, conflict, pending }

class SyncQueueItem {
  final String id;
  final OperationType operationType;
  final Map<String, dynamic> data;
  final QueueStatus status;
  final int retryCount;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? completedAt;

  SyncQueueItem({required this.id, required this.operationType, required this.data, this.status = QueueStatus.pending, this.retryCount = 0, this.errorMessage, required this.createdAt, this.completedAt});

  SyncQueueItem copyWith({String? id, OperationType? operationType, Map<String, dynamic>? data, QueueStatus? status, int? retryCount, String? errorMessage, DateTime? createdAt, DateTime? completedAt}) {
    return SyncQueueItem(id: id ?? this.id, operationType: operationType ?? this.operationType, data: data ?? this.data, status: status ?? this.status, retryCount: retryCount ?? this.retryCount, errorMessage: errorMessage ?? this.errorMessage, createdAt: createdAt ?? this.createdAt, completedAt: completedAt ?? this.completedAt);
  }
}

enum OperationType { create, update, delete }

enum QueueStatus { pending, completed, failed }
