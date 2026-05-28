import 'api_response.dart';
import 'mock_data.dart';

class DashboardData {
  final String cadetName;
  final String course;
  final String trainingStage;
  final String assignedFto;
  final String assignedInstructor;
  final int overallStudyProgress;
  final Map<String, dynamic> upcomingFlight;
  final Map<String, dynamic> logbook;

  const DashboardData({
    required this.cadetName,
    required this.course,
    required this.trainingStage,
    required this.assignedFto,
    required this.assignedInstructor,
    required this.overallStudyProgress,
    required this.upcomingFlight,
    required this.logbook,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        cadetName: json['cadet_name'] as String,
        course: json['course'] as String,
        trainingStage: json['training_stage'] as String,
        assignedFto: json['assigned_fto'] as String,
        assignedInstructor: json['assigned_instructor'] as String,
        overallStudyProgress: json['overall_study_progress'] as int,
        upcomingFlight: json['upcoming_flight'] as Map<String, dynamic>,
        logbook: json['logbook'] as Map<String, dynamic>,
      );
}

class DashboardService {
  Future<ApiResponse<DashboardData>> getDashboard() async {
    try {
      // Simulate GET /toga/cadet/dashboard
      await Future.delayed(const Duration(seconds: 1));
      final data = DashboardData.fromJson(MockData.dashboardData);
      return ApiResponse.success(data);
    } catch (e) {
      return ApiResponse.error('Failed to load dashboard. Please try again.');
    }
  }
}