import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_notes/core/di/injection.dart';
import 'package:offline_notes/core/theme/app_theme.dart';
import 'package:offline_notes/features/notes/presentations/bloc/notes_bloc.dart';
import 'package:offline_notes/routes/app_router.dart';

class NotesApp extends StatelessWidget {
  const NotesApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider<NotesBloc>(create: (context) => getIt<NotesBloc>()..add(LoadNotesRequested()))],
      child: MaterialApp(title: 'Notes App', theme: AppTheme.lightTheme, darkTheme: AppTheme.darkTheme, themeMode: ThemeMode.system, debugShowCheckedModeBanner: false, onGenerateRoute: AppRouter.generateRoute, initialRoute: AppRouter.notes, scaffoldMessengerKey: AppRouter.scaffoldMessengerKey),
    );
  }
}
