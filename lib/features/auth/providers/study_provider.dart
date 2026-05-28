import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../shared/services/study_service.dart';
import '../../../shared/services/api_response.dart';
import '../data/models/study_subject.dart';

// Service provider
final studyServiceProvider =
    Provider<StudyService>((ref) => StudyService());

// All subjects state
class StudyNotifier extends StateNotifier<ApiResponse<List<StudySubject>>> {
  final StudyService _service;

  StudyNotifier(this._service) : super(ApiResponse.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = ApiResponse.loading();
    final result = await _service.getSubjects();
    state = result;
  }

  void toggleChapter(String subjectId, int chapterIndex) {
    if (!state.isSuccess || state.data == null) return;
    final subjects = state.data!.map((subject) {
      if (subject.id != subjectId) return subject;
      final chapters = List<Chapter>.from(subject.chapters);
      chapters[chapterIndex] = chapters[chapterIndex].copyWith(
        completed: !chapters[chapterIndex].completed,
      );
      return subject.copyWith(chapters: chapters);
    }).toList();
    state = ApiResponse.success(subjects);
  }
}

final studyProvider =
    StateNotifierProvider<StudyNotifier, ApiResponse<List<StudySubject>>>((ref) {
  final service = ref.read(studyServiceProvider);
  return StudyNotifier(service);
});

// Search/filter query
final studySearchProvider = StateProvider<String>((ref) => '');
final studyFilterProvider = StateProvider<String>((ref) => 'All');

// Filtered subjects derived provider
final filteredSubjectsProvider = Provider<List<StudySubject>>((ref) {
  final state = ref.watch(studyProvider);
  if (!state.isSuccess || state.data == null) return [];

  final query = ref.watch(studySearchProvider).toLowerCase();
  final filter = ref.watch(studyFilterProvider);

  return state.data!.where((subject) {
    final matchesSearch = subject.subject.toLowerCase().contains(query);
    final matchesFilter = filter == 'All' || subject.status == filter;
    return matchesSearch && matchesFilter;
  }).toList();
});