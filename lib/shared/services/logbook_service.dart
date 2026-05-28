import 'package:airman_toga_assessment/features/auth/data/models/logbook_summary.dart';

import 'api_response.dart';
import 'mock_data.dart';

class LogbookService {
  Future<ApiResponse<LogbookSummary>> getLogbookSummary() async {
    try {
      // Simulate GET /toga/logbook/summary
      await Future.delayed(const Duration(seconds: 1));
      return ApiResponse.success(MockData.logbookSummary);
    } catch (e) {
      return ApiResponse.error('Failed to load logbook. Please try again.');
    }
  }
}