import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:offline_notes/core/constants/api_constants.dart';
import 'package:offline_notes/core/network/dio_client.dart';
import 'package:offline_notes/core/utils/logger.dart';
import 'package:offline_notes/features/notes/data/datasources/notes_remote_data_source.dart';
import 'package:offline_notes/features/notes/data/models/note_model.dart';
import 'package:offline_notes/features/notes/domain/entities/note.dart';

class NotesRemoteDataSourceImpl implements NotesRemoteDataSource {
  final DioClient _dioClient;

  NotesRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<NoteModel>> getNotes() async {
    try {
      final response = await _dioClient.get(ApiConstants.notes);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => NoteModel.fromEntity(Note.fromJson(json))).toList();
      }

      throw Exception('Failed to fetch notes from server');
    } catch (e) {
      Logger.network('Failed to get notes from server: $e');
      rethrow;
    }
  }

  @override
  Future<NoteModel?> getNote(String id) async {
    try {
      final endpoint = ApiConstants.note.replaceAll('{id}', id);
      final response = await _dioClient.get(endpoint);

      if (response.statusCode == 200) {
        return NoteModel.fromEntity(Note.fromJson(response.data));
      }

      if (response.statusCode == 404) {
        return null;
      }

      throw Exception('Failed to fetch note from server: $id');
    } catch (e) {
      Logger.network('Failed to get note from server: $id', e);
      rethrow;
    }
  }

  @override
  Future<NoteModel> createNote(NoteModel note) async {
    try {
      final response = await _dioClient.post(ApiConstants.notes, data: note.toEntity().toJson());

      if (response.statusCode == 201) {
        return NoteModel.fromEntity(Note.fromJson(response.data));
      }

      throw Exception('Failed to create note on server');
    } catch (e) {
      Logger.network('Failed to create note on server', e);
      rethrow;
    }
  }

  @override
  Future<NoteModel> updateNote(NoteModel note) async {
    try {
      final endpoint = ApiConstants.note.replaceAll('{id}', note.id);
      final response = await _dioClient.put(endpoint, data: note.toEntity().toJson());

      if (response.statusCode == 200) {
        return NoteModel.fromEntity(Note.fromJson(response.data));
      }

      throw Exception('Failed to update note on server: ${note.id}');
    } catch (e) {
      Logger.network('Failed to update note on server: ${note.id}', e);
      rethrow;
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      final endpoint = ApiConstants.note.replaceAll('{id}', id);
      final response = await _dioClient.delete(endpoint);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete note on server: $id');
      }

      Logger.network('Deleted note from server: $id');
    } catch (e) {
      Logger.network('Failed to delete note on server: $id', e);
      rethrow;
    }
  }
}
