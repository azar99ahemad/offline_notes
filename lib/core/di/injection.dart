import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:offline_notes/core/network/connectivity_service.dart';
import 'package:offline_notes/core/network/dio_client.dart';
import 'package:offline_notes/core/network/network_info.dart';
import 'package:offline_notes/core/services/conflict_resolver.dart';
import 'package:offline_notes/core/services/queue_service.dart';
import 'package:offline_notes/core/services/sync_service.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_local_data_source_impl.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_remote_data_source.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_remote_data_source_impl.dart';
import 'package:offline_notes/features/notes/data/models/note_model.dart';
import 'package:offline_notes/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:offline_notes/features/notes/domain/repositories/notes_repository.dart';
import 'package:offline_notes/features/notes/domain/usecases/create_note.dart';
import 'package:offline_notes/features/notes/domain/usecases/delete_note.dart';
import 'package:offline_notes/features/notes/domain/usecases/get_notes.dart';
import 'package:offline_notes/features/notes/domain/usecases/resolve_conflict.dart';
import 'package:offline_notes/features/notes/domain/usecases/sync_notes.dart';
import 'package:offline_notes/features/notes/domain/usecases/update_note.dart';
import 'package:offline_notes/features/notes/presentations/bloc/notes_bloc.dart';

import 'package:path_provider/path_provider.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  // External dependencies
  await _initExternal();

  // Core
  getIt.registerLazySingleton<ConnectivityService>(() => ConnectivityService(getIt(), getIt()));

  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));

  getIt.registerLazySingleton<DioClient>(() => DioClient());

  getIt.registerLazySingleton<QueueService>(() => QueueService());

  getIt.registerLazySingleton<ConflictResolver>(() => ConflictResolver(getIt()));

  getIt.registerLazySingleton<SyncService>(() => SyncService(repository: getIt(), connectivityService: getIt(), queueService: getIt(), conflictResolver: getIt()));

  // Data Sources
  getIt.registerLazySingleton<NotesLocalDataSource>(() => NotesLocalDataSourceImpl());

  getIt.registerLazySingleton<NotesRemoteDataSource>(() => NotesRemoteDataSourceImpl(getIt()));

  // Repository
  getIt.registerLazySingleton<NotesRepository>(() => NotesRepositoryImpl(localDataSource: getIt(), remoteDataSource: getIt(), networkInfo: getIt(), queueService: getIt()));

  // Use Cases
  getIt.registerLazySingleton(() => GetNotes(getIt()));
  getIt.registerLazySingleton(() => CreateNote(getIt()));
  getIt.registerLazySingleton(() => UpdateNote(getIt()));
  getIt.registerLazySingleton(() => DeleteNote(getIt()));
  getIt.registerLazySingleton(() => SyncNotes(getIt()));
  getIt.registerLazySingleton(() => ResolveConflict(getIt()));

  // BLoC
  getIt.registerFactory(() => NotesBloc(getNotes: getIt(), createNote: getIt(), updateNote: getIt(), deleteNote: getIt(), syncNotes: getIt(), resolveConflict: getIt()));
}

Future<void> _initExternal() async {
  // Hive
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);
  Hive.registerAdapter(NoteModelAdapter());
  Hive.registerAdapter(SyncQueueItemAdapter());

  await Hive.openBox<NoteModel>('notes');
  await Hive.openBox<SyncQueueItem>('sync_queue');

  // Connectivity
  getIt.registerLazySingleton(() => Connectivity());
  getIt.registerLazySingleton(() => InternetConnectionChecker());
}
