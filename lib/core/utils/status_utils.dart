class StatusUtils {
  /// Business rule: 0% = Not Started, 1–99% = In Progress, 100% = Completed
  static String progressToStatus(int progress) {
    if (progress <= 0) return 'Not Started';
    if (progress >= 100) return 'Completed';
    return 'In Progress';
  }

  static bool isValidProgress(int progress) {
    return progress >= 0 && progress <= 100;
  }

  static bool isValidScore(int score) {
    return score >= 0 && score <= 100;
  }
}