import 'package:flutter/material.dart';
import 'package:offline_notes/features/notes/presentations/pages/add_edit_note_page.dart';
import 'package:offline_notes/features/notes/presentations/pages/conflict_page.dart';
import 'package:offline_notes/features/notes/presentations/pages/notes_page.dart';

class AppRouter {
  static const String notes = '/';
  static const String addEditNote = '/note';
  static const String conflict = '/conflict';

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case notes:
        return MaterialPageRoute(builder: (_) => const NotesPage());

      case addEditNote:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(builder: (_) => AddEditNotePage(noteId: args?['noteId'] as String?));

      case conflict:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(builder: (_) => ConflictPage(conflictId: args?['conflictId'] as String));

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Page not found')),
      ),
    );
  }
}
