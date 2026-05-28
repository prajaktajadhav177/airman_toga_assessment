import 'package:airman_toga_assessment/features/auth/data/models/study_subject.dart';

import 'api_response.dart';
import 'mock_data.dart';

class StudyService {
  Future<ApiResponse<List<StudySubject>>> getSubjects() async {
    try {
      // Simulate GET /toga/study/subjects
      await Future.delayed(const Duration(seconds: 1));
      return ApiResponse.success(MockData.studySubjects);
    } catch (e) {
      return ApiResponse.error('Failed to load subjects. Please try again.');
    }
  }

  Future<ApiResponse<StudySubject>> getSubjectById(String id) async {
    try {
      // Simulate GET /toga/study/subjects/{id}
      await Future.delayed(const Duration(milliseconds: 800));
      final subject = MockData.studySubjects.firstWhere(
        (s) => s.id == id,
        orElse: () => throw Exception('Subject not found'),
      );
      return ApiResponse.success(subject);
    } catch (e) {
      return ApiResponse.error('Subject not found.');
    }
  }
}