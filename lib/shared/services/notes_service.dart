import 'dart:convert';
import 'dart:math';
import 'package:airman_toga_assessment/features/auth/data/models/study_note.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/storage/hive_storage.dart';
import 'api_response.dart';

class NotesService {
  final _uuid = const Uuid();

  List<StudyNote> getAllNotes() {
    try {
      final box = HiveStorage.notesBox;
      return box.values
          .map((raw) => StudyNote.fromJson(
                jsonDecode(raw as String) as Map<String, dynamic>,
              ))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  Future<ApiResponse<StudyNote>> saveNote({
    required String title,
    required String content,
    required String subject,
  }) async {
    try {
      final note = StudyNote(
        id: _uuid.v4(),
        title: title,
        content: content,
        subject: subject,
        createdAt: DateTime.now(),
        syncStatus: SyncStatus.pendingSync,
      );
      await HiveStorage.put(
        HiveStorage.notesBox,
        note.id,
        jsonEncode(note.toJson()),
      );
      return ApiResponse.success(note);
    } catch (e) {
      return ApiResponse.error('Failed to save note.');
    }
  }

  Future<ApiResponse<StudyNote>> syncNote(String noteId) async {
    try {
      // Update status to syncing
      final notes = getAllNotes();
      final note = notes.firstWhere((n) => n.id == noteId);
      final syncing = note.copyWith(syncStatus: SyncStatus.syncing);
      await HiveStorage.put(
        HiveStorage.notesBox,
        noteId,
        jsonEncode(syncing.toJson()),
      );

      // Simulate POST /toga/study/notes
      await Future.delayed(
        Duration(seconds: AppConstants.syncDelaySeconds),
      );

      // Simulate 80% success rate
      final success = Random().nextDouble() < AppConstants.syncSuccessRate;

      final updated = note.copyWith(
        syncStatus: success ? SyncStatus.synced : SyncStatus.failed,
      );
      await HiveStorage.put(
        HiveStorage.notesBox,
        noteId,
        jsonEncode(updated.toJson()),
      );

      if (success) {
        return ApiResponse.success(updated);
      } else {
        return ApiResponse.error('Sync failed. Tap retry to try again.');
      }
    } catch (e) {
      return ApiResponse.error('Sync error. Please try again.');
    }
  }

  Future<void> deleteNote(String noteId) async {
    await HiveStorage.delete(HiveStorage.notesBox, noteId);
  }
}