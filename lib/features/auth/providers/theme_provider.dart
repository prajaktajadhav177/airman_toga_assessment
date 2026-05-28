import 'package:airman_toga_assessment/core/storage/hive_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeNotifier extends StateNotifier<bool> {
  // true = dark mode
  ThemeNotifier() : super(true) {
    _load();
  }

  void _load() {
    final saved = HiveStorage.get<bool>(
      HiveStorage.sessionBox,
      'is_dark_mode',
    );
    state = saved ?? true;
  }

  Future<void> toggle() async {
    state = !state;
    await HiveStorage.put(
      HiveStorage.sessionBox,
      'is_dark_mode',
      state,
    );
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier();
});