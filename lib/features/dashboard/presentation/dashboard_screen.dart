import 'package:airman_toga_assessment/features/auth/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/dashboard/providers/dashboard_provider.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashState = ref.watch(dashboardProvider);
    final authState = ref.watch(authProvider);
    final isDark = ref.watch(themeProvider);

    return Scaffold(
      appBar: TogaAppBar(
        title: 'TOGA',
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => ref.read(themeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: dashState.isLoading
          ? const LoadingWidget(message: 'Loading your dashboard...')
          : dashState.hasError
              ? AppErrorWidget(
                  message: dashState.error!,
                  onRetry: () => ref.read(dashboardProvider.notifier).fetch(),
                )
              : RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => ref.read(dashboardProvider.notifier).fetch(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _WelcomeBanner(
                          name: authState.name ?? 'Cadet',
                          course: dashState.data?.course ?? '',
                          stage: dashState.data?.trainingStage ?? '',
                        ),
                        const SizedBox(height: 20),
                        _OverallProgress(
                          progress: dashState.data?.overallStudyProgress ?? 0,
                        ),
                        const SizedBox(height: 20),
                        _UpcomingFlightCard(
                          flight: dashState.data?.upcomingFlight ?? {},
                        ),
                        const SizedBox(height: 20),
                        _QuickStats(logbook: dashState.data?.logbook ?? {}),
                        const SizedBox(height: 20),
                        const _QuickNavGrid(),
                        const SizedBox(height: 20),
                        _AssignmentInfo(
                          fto: dashState.data?.assignedFto ?? '',
                          instructor: dashState.data?.assignedInstructor ?? '',
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final String name;
  final String course;
  final String stage;

  const _WelcomeBanner({
    required this.name,
    required this.course,
    required this.stage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D2040), Color(0xFF1A3A6B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: AppTextStyles.heading2.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: Text(
                    '$course · $stage',
                    style: AppTextStyles.caption.copyWith(color: AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent.withOpacity(0.3)),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.accent, size: 28),
          ),
        ],
      ),
    );
  }
}

class _OverallProgress extends StatelessWidget {
  final int progress;
  const _OverallProgress({required this.progress});

  @override
  Widget build(BuildContext context) {
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondary
        : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.divider
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Study Progress',
                style: AppTextStyles.subtitle.copyWith(color: textPrimary),
              ),
              Text(
                '$progress%',
                style: AppTextStyles.heading3.copyWith(color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress / 100,
              minHeight: 10,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.divider
                  : Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            progress >= 100
                ? 'All subjects completed!'
                : progress > 0
                    ? 'Keep going — you\'re making great progress'
                    : 'Start studying to track your progress',
            style: AppTextStyles.caption.copyWith(color: textSecondary),
          ),
        ],
      ),
    );
  }
}

class _UpcomingFlightCard extends StatelessWidget {
  final Map<String, dynamic> flight;
  const _UpcomingFlightCard({required this.flight});

  @override
  Widget build(BuildContext context) {
    if (flight.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accentGold.withOpacity(0.12),
            AppColors.accentGold.withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flight_rounded, color: AppColors.accentGold, size: 18),
              const SizedBox(width: 8),
              Text(
                'UPCOMING FLIGHT',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.accentGold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            flight['lesson'] ?? '',
            style: AppTextStyles.heading3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _FlightInfoChip(icon: Icons.airplanemode_active_rounded, label: flight['aircraft'] ?? ''),
              const SizedBox(width: 10),
              _FlightInfoChip(icon: Icons.calendar_today_rounded, label: flight['date'] ?? ''),
              const SizedBox(width: 10),
              _FlightInfoChip(icon: Icons.access_time_rounded, label: flight['time'] ?? ''),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlightInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FlightInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _QuickStats extends StatelessWidget {
  final Map<String, dynamic> logbook;
  const _QuickStats({required this.logbook});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.flight_takeoff_rounded,
            label: 'Total Hours',
            value: '${logbook['total_hours'] ?? 0}h',
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.person_outlined,
            label: 'Solo Hours',
            value: '${logbook['solo_hours'] ?? 0}h',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.event_available_rounded,
            label: 'Last Flight',
            value: logbook['last_flight'] ?? '-',
            color: AppColors.accentGold,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondary
        : AppColors.lightTextSecondary;
    final borderColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.divider
        : Colors.grey.shade200;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.heading3.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: textSecondary),
          ),
        ],
      ),
    );
  }
}

class _QuickNavGrid extends StatelessWidget {
  const _QuickNavGrid();

  final List<Map<String, dynamic>> _navItems = const [
    {'icon': Icons.menu_book_rounded, 'label': 'Study', 'route': AppRoutes.studySubjects, 'color': AppColors.info},
    {'icon': Icons.note_alt_rounded, 'label': 'Notes', 'route': AppRoutes.notes, 'color': AppColors.success},
    {'icon': Icons.book_rounded, 'label': 'Logbook', 'route': AppRoutes.logbook, 'color': AppColors.accentGold},
    {'icon': Icons.notifications_rounded, 'label': 'Updates', 'route': AppRoutes.notifications, 'color': AppColors.error},
  ];

  @override
  Widget build(BuildContext context) {
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondary
        : AppColors.lightTextSecondary;
    final borderColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.divider
        : Colors.grey.shade200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK ACCESS',
          style: AppTextStyles.caption.copyWith(
            color: textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: _navItems.length,
          itemBuilder: (context, index) {
            final item = _navItems[index];
            return GestureDetector(
              onTap: () => context.push(item['route'] as String),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: (item['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['label'] as String,
                      style: AppTextStyles.caption.copyWith(color: textPrimary),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AssignmentInfo extends StatelessWidget {
  final String fto;
  final String instructor;
  const _AssignmentInfo({required this.fto, required this.instructor});

  @override
  Widget build(BuildContext context) {
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondary
        : AppColors.lightTextSecondary;
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final borderColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.divider
        : Colors.grey.shade200;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRAINING ASSIGNMENT',
            style: AppTextStyles.caption.copyWith(
              color: textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          _InfoRow(icon: Icons.business_rounded, label: 'FTO', value: fto),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.school_rounded, label: 'Instructor', value: instructor),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textSecondary
        : AppColors.lightTextSecondary;
    final textPrimary = Theme.of(context).colorScheme.onSurface;

    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.accent),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: AppTextStyles.caption.copyWith(color: textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.caption.copyWith(color: textPrimary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}