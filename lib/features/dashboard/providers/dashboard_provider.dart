import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../shared/services/api_response.dart';
import '../../../shared/services/dashboard_service.dart';

final dashboardServiceProvider =
    Provider<DashboardService>((ref) {
  return DashboardService();
});

class DashboardNotifier
    extends StateNotifier<ApiResponse<DashboardData>> {
  final DashboardService _service;

  DashboardNotifier(this._service)
      : super(ApiResponse.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = ApiResponse.loading();

    final result = await _service.getDashboard();

    state = result;
  }
}

final dashboardProvider = StateNotifierProvider<
    DashboardNotifier,
    ApiResponse<DashboardData>>((ref) {
  final service = ref.read(dashboardServiceProvider);

  return DashboardNotifier(service);
});