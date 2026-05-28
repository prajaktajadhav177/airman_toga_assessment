import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFF0A1628);      // Deep navy
  static const Color primaryLight = Color(0xFF1A3A6B); // Aviation blue
  static const Color accent = Color(0xFF00D4FF);        // Cyan/HUD blue
  static const Color accentGold = Color(0xFFF5A623);   // Instrument gold

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Sync Status
  static const Color synced = Color(0xFF22C55E);
  static const Color syncing = Color(0xFF3B82F6);
  static const Color pendingSync = Color(0xFFF59E0B);
  static const Color failedSync = Color(0xFFEF4444);

  // Subject Status
  static const Color notStarted = Color(0xFF6B7280);
  static const Color inProgress = Color(0xFF3B82F6);
  static const Color completed = Color(0xFF22C55E);

  // Neutral
  static const Color surface = Color(0xFF0F1E35);
  static const Color cardDark = Color(0xFF162032);
  static const Color cardLight = Color(0xFFF8FAFC);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color divider = Color(0xFF1E3A5F);

  // Light theme
  static const Color lightBackground = Color(0xFFF1F5F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
}