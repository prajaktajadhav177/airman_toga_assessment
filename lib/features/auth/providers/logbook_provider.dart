import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../shared/services/logbook_service.dart';
import '../../../shared/services/api_response.dart';
import '../data/models/logbook_summary.dart';

// Service provider
final logbookServiceProvider =
    Provider<LogbookService>((ref) => LogbookService());

// Logbook state
class LogbookNotifier extends StateNotifier<ApiResponse<LogbookSummary>> {
  final LogbookService _service;

  LogbookNotifier(this._service) : super(ApiResponse.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = ApiResponse.loading();
    final result = await _service.getLogbookSummary();
    state = result;
  }
}

final logbookProvider =
    StateNotifierProvider<LogbookNotifier, ApiResponse<LogbookSummary>>((ref) {
  final service = ref.read(logbookServiceProvider);
  return LogbookNotifier(service);
});