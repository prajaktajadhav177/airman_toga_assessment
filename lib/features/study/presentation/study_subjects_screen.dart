import 'package:airman_toga_assessment/features/auth/data/models/study_subject.dart';
import 'package:airman_toga_assessment/features/auth/providers/study_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class StudySubjectsScreen extends ConsumerWidget {
  const StudySubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studyState = ref.watch(studyProvider);
    final filtered = ref.watch(filteredSubjectsProvider);
    final filter = ref.watch(studyFilterProvider);

    return Scaffold(
      appBar: const TogaAppBar(title: 'Study Subjects', showBack: true),
      body: Column(
        children: [
          _SearchAndFilter(currentFilter: filter),
          Expanded(
            child: studyState.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: ShimmerList(count: 5, itemHeight: 100),
                  )
                : studyState.hasError
                    ? AppErrorWidget(
                        message: studyState.error!,
                        onRetry: () => ref.read(studyProvider.notifier).fetch(),
                      )
                    : filtered.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.search_off_rounded,
                            title: 'No subjects found',
                            subtitle: 'Try adjusting your search or filter.',
                          )
                        : RefreshIndicator(
                            color: AppColors.accent,
                            onRefresh: () => ref.read(studyProvider.notifier).fetch(),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(20),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _SubjectCard(subject: filtered[index]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _SearchAndFilter extends ConsumerWidget {
  final String currentFilter;
  const _SearchAndFilter({required this.currentFilter});

  static const _filters = ['All', 'Not Started', 'In Progress', 'Completed'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.surface : Colors.grey.shade100;
    final borderColor = isDark ? AppColors.divider : Colors.grey.shade300;
    final textSecondary = isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => ref.read(studySearchProvider.notifier).state = v,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: 'Search subjects...',
              prefixIcon: Icon(Icons.search_rounded, color: textSecondary),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accent, width: 2),
              ),
              filled: true,
              fillColor: fillColor,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final isSelected = currentFilter == f;
                return GestureDetector(
                  onTap: () => ref.read(studyFilterProvider.notifier).state = f,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accent : fillColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.accent : borderColor,
                      ),
                    ),
                    child: Text(
                      f,
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected ? AppColors.primary : textSecondary,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final StudySubject subject;
  const _SubjectCard({required this.subject});

  Color get _progressColor {
    if (subject.progress >= 100) return AppColors.success;
    if (subject.progress > 0) return AppColors.info;
    return AppColors.textSecondary;
  }

  IconData get _subjectIcon {
    switch (subject.subject) {
      case 'Air Regulations': return Icons.gavel_rounded;
      case 'Meteorology': return Icons.cloud_rounded;
      case 'Navigation': return Icons.explore_rounded;
      case 'Technical General': return Icons.settings_rounded;
      case 'Technical Specific': return Icons.airplanemode_active_rounded;
      case 'Air Navigation': return Icons.map_rounded;
      case 'RTR / Communication': return Icons.radio_rounded;
      default: return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final textSecondary = isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final borderColor = isDark ? AppColors.divider : Colors.grey.shade200;
    final progressBg = isDark ? AppColors.divider : Colors.grey.shade200;

    return GestureDetector(
      onTap: () => context.push('/study/${subject.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _progressColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_subjectIcon, color: _progressColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.subject,
                        style: AppTextStyles.subtitle.copyWith(color: textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${subject.lessonsCompleted}/${subject.totalLessons} lessons',
                        style: AppTextStyles.caption.copyWith(color: textSecondary),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: subject.status, small: true),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: subject.progress / 100,
                      minHeight: 7,
                      backgroundColor: progressBg,
                      valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${subject.progress}%',
                  style: AppTextStyles.caption.copyWith(
                    color: _progressColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.quiz_rounded, size: 13, color: textSecondary),
                const SizedBox(width: 4),
                Text('Quiz: ${subject.quizScore}%',
                    style: AppTextStyles.caption.copyWith(color: textSecondary)),
                const SizedBox(width: 16),
                Icon(Icons.list_alt_rounded, size: 13, color: textSecondary),
                const SizedBox(width: 4),
                Text('${subject.chapters.length} chapters',
                    style: AppTextStyles.caption.copyWith(color: textSecondary)),
                const Spacer(),
                Icon(Icons.arrow_forward_ios_rounded, size: 13, color: textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}