import '../../../../core/utils/status_utils.dart';

class StudySubject {
  final String id;
  final String subject;
  final int progress;
  final int lessonsCompleted;
  final int totalLessons;
  final int quizScore;
  final String status;
  final List<Chapter> chapters;

  const StudySubject({
    required this.id,
    required this.subject,
    required this.progress,
    required this.lessonsCompleted,
    required this.totalLessons,
    required this.quizScore,
    required this.status,
    required this.chapters,
  });

  factory StudySubject.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['progress'] as int? ?? 0;
    final clampedProgress = rawProgress.clamp(0, 100);

    return StudySubject(
      id: json['id'] as String? ?? '',
      subject: json['subject'] as String,
      progress: clampedProgress,
      lessonsCompleted: json['lessons_completed'] as int? ?? 0,
      totalLessons: json['total_lessons'] as int? ?? 0,
      quizScore: (json['quiz_score'] as int? ?? 0).clamp(0, 100),
      // Derive status from progress — enforces business rule
      status: StatusUtils.progressToStatus(clampedProgress),
      chapters: (json['chapters'] as List<dynamic>?)
              ?.map((c) => Chapter.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'progress': progress,
        'lessons_completed': lessonsCompleted,
        'total_lessons': totalLessons,
        'quiz_score': quizScore,
        'status': status,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };

  StudySubject copyWith({List<Chapter>? chapters}) => StudySubject(
        id: id,
        subject: subject,
        progress: progress,
        lessonsCompleted: lessonsCompleted,
        totalLessons: totalLessons,
        quizScore: quizScore,
        status: status,
        chapters: chapters ?? this.chapters,
      );
}

class Chapter {
  final String chapter;
  final bool completed;

  const Chapter({
    required this.chapter,
    required this.completed,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        chapter: json['chapter'] as String,
        completed: json['completed'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'chapter': chapter,
        'completed': completed,
      };

  Chapter copyWith({bool? completed}) => Chapter(
        chapter: chapter,
        completed: completed ?? this.completed,
      );
}