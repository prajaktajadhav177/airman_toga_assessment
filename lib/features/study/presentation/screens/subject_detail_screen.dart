import 'package:airman_toga_assessment/features/auth/data/models/study_subject.dart';
import 'package:airman_toga_assessment/features/auth/providers/study_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class SubjectDetailScreen extends ConsumerWidget {
  final String subjectId;
  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studyState = ref.watch(studyProvider);

    if (studyState.isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Loading subject...'),
      );
    }

    if (studyState.hasError) {
      return Scaffold(
        appBar: const TogaAppBar(title: 'Subject Detail', showBack: true),
        body: AppErrorWidget(message: studyState.error!),
      );
    }

    final subject = studyState.data?.firstWhere(
      (s) => s.id == subjectId,
      orElse: () => studyState.data!.first,
    );

    if (subject == null) {
      return const Scaffold(
        body: Center(child: Text('Subject not found')),
      );
    }

    return Scaffold(
      appBar: TogaAppBar(
        title: subject.subject,
        showBack: true,
        showNotificationBell: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SubjectHeader(subject: subject),
            const SizedBox(height: 20),
            _StatsRow(subject: subject),
            const SizedBox(height: 24),
            _ChaptersList(subject: subject, ref: ref),
            const SizedBox(height: 24),
            _QuizScoreCard(score: subject.quizScore),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Subject Header ─────────────────────────────────────────────────────────────
class _SubjectHeader extends StatelessWidget {
  final StudySubject subject;
  const _SubjectHeader({required this.subject});

  Color get _color {
    if (subject.progress >= 100) return AppColors.success;
    if (subject.progress > 0) return AppColors.info;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _color.withOpacity(0.15),
            _color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(status: subject.status),
              Text(
                '${subject.progress}%',
                style: AppTextStyles.heading2.copyWith(color: _color),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: subject.progress / 100,
              minHeight: 10,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(_color),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${subject.lessonsCompleted} of ${subject.totalLessons} lessons completed',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final StudySubject subject;
  const _StatsRow({required this.subject});

  @override
  Widget build(BuildContext context) {
    final completed =
        subject.chapters.where((c) => c.completed).length;

    return Row(
      children: [
        Expanded(
          child: _DetailStat(
            label: 'Chapters',
            value: '${subject.chapters.length}',
            icon: Icons.list_alt_rounded,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailStat(
            label: 'Done',
            value: '$completed',
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailStat(
            label: 'Remaining',
            value: '${subject.chapters.length - completed}',
            icon: Icons.pending_rounded,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DetailStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style:
                AppTextStyles.heading3.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Chapters List ─────────────────────────────────────────────────────────────
class _ChaptersList extends StatelessWidget {
  final StudySubject subject;
  final WidgetRef ref;

  const _ChaptersList({required this.subject, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHAPTERS',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        ...subject.chapters.asMap().entries.map((entry) {
          final index = entry.key;
          final chapter = entry.value;
          return GestureDetector(
            onTap: () => ref
                .read(studyProvider.notifier)
                .toggleChapter(subject.id, index),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: chapter.completed
                    ? AppColors.success.withOpacity(0.08)
                    : Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: chapter.completed
                      ? AppColors.success.withOpacity(0.3)
                      : AppColors.divider,
                ),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: chapter.completed
                          ? AppColors.success
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: chapter.completed
                            ? AppColors.success
                            : AppColors.divider,
                        width: 2,
                      ),
                    ),
                    child: chapter.completed
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 14)
                        : Center(
                            child: Text(
                              '${index + 1}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      chapter.chapter,
                      style: AppTextStyles.body.copyWith(
                        color: chapter.completed
                            ? AppColors.success
                            : AppColors.textPrimary,
                        decoration: chapter.completed
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppColors.success,
                      ),
                    ),
                  ),
                  Icon(
                    chapter.completed
                        ? Icons.lock_open_rounded
                        : Icons.lock_outline_rounded,
                    size: 16,
                    color: chapter.completed
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ── Quiz Score Card ───────────────────────────────────────────────────────────
class _QuizScoreCard extends StatelessWidget {
  final int score;
  const _QuizScoreCard({required this.score});

  Color get _color {
    if (score >= 85) return AppColors.success;
    if (score >= 60) return AppColors.warning;
    if (score > 0) return AppColors.error;
    return AppColors.textSecondary;
  }

  String get _label {
    if (score >= 85) return 'Excellent';
    if (score >= 60) return 'Needs Review';
    if (score > 0) return 'Retake Recommended';
    return 'Not Attempted';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.quiz_rounded, color: _color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiz Score',
                  style: AppTextStyles.subtitle
                      .copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  _label,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            score > 0 ? '$score%' : '—',
            style: AppTextStyles.heading2.copyWith(color: _color),
          ),
        ],
      ),
    );
  }
}