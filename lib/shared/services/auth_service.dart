import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/storage/hive_storage.dart';
import '../../features/auth/data/models/cadet_profile.dart';
import 'api_response.dart';
import 'mock_data.dart';

class AuthService {
  Future<ApiResponse<CadetProfile>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Simulate POST /auth/login
      await Future.delayed(const Duration(seconds: 2));

      final profile = MockData.cadetProfile.copyWith(
        token: AppConstants.mockToken,
      );

      // Persist session
      await HiveStorage.put(
        HiveStorage.sessionBox,
        'cadet_profile',
        jsonEncode(profile.toJson()),
      );

      return ApiResponse.success(profile);
    } catch (e) {
      return ApiResponse.error('Login failed. Please try again.');
    }
  }

  Future<ApiResponse<CadetProfile>> getSession() async {
    try {
      final raw = HiveStorage.get<String>(
        HiveStorage.sessionBox,
        'cadet_profile',
      );
      if (raw == null) return ApiResponse.error('No session found.');
      final profile = CadetProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return ApiResponse.success(profile);
    } catch (e) {
      return ApiResponse.error('Session expired. Please log in again.');
    }
  }

  Future<void> logout() async {
    await HiveStorage.delete(HiveStorage.sessionBox, 'cadet_profile');
  }

  bool get isLoggedIn {
    final raw = HiveStorage.get<String>(
      HiveStorage.sessionBox,
      'cadet_profile',
    );
    return raw != null;
  }
}