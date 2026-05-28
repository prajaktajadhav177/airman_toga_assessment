import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../shared/services/notes_service.dart';
import '../../../shared/services/api_response.dart';
import '../data/models/study_note.dart';

// Service provider
final notesServiceProvider =
    Provider<NotesService>((ref) => NotesService());

// Notes list state
class NotesNotifier extends StateNotifier<List<StudyNote>> {
  final NotesService _service;

  NotesNotifier(this._service) : super([]) {
    _load();
  }

  void _load() {
    state = _service.getAllNotes();
  }

  Future<ApiResponse<StudyNote>> addNote({
    required String title,
    required String content,
    required String subject,
  }) async {
    final result = await _service.saveNote(
      title: title,
      content: content,
      subject: subject,
    );
    if (result.isSuccess) {
      _load();
    }
    return result;
  }

  Future<ApiResponse<StudyNote>> syncNote(String noteId) async {
    // Optimistically set syncing state in UI
    state = state.map((n) {
      if (n.id != noteId) return n;
      return n.copyWith(syncStatus: SyncStatus.syncing);
    }).toList();

    final result = await _service.syncNote(noteId);

    // Reload from storage to get final state
    _load();
    return result;
  }

  Future<void> deleteNote(String noteId) async {
    await _service.deleteNote(noteId);
    _load();
  }
}

final notesProvider =
    StateNotifierProvider<NotesNotifier, List<StudyNote>>((ref) {
  final service = ref.read(notesServiceProvider);
  return NotesNotifier(service);
});