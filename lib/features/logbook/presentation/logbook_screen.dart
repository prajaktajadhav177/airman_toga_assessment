import 'package:airman_toga_assessment/features/auth/data/models/logbook_summary.dart';
import 'package:airman_toga_assessment/features/auth/providers/logbook_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';

import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/toga_app_bar.dart';

class LogbookScreen extends ConsumerWidget {
  const LogbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(logbookProvider);

    return Scaffold(
      appBar: const TogaAppBar(
        title: 'Flight Logbook',
        showBack: true,
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Loading logbook...')
          : state.hasError
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () =>
                      ref.read(logbookProvider.notifier).fetch(),
                )
              : RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () =>
                      ref.read(logbookProvider.notifier).fetch(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HoursSummaryCard(summary: state.data!),
                        const SizedBox(height: 20),
                        _HoursBreakdown(summary: state.data!),
                        const SizedBox(height: 24),
                        _RecentFlightsSection(
                            entries: state.data!.recentEntries),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }
}

// ── Hours Summary Card ─────────────────────────────────────────────────────────
class _HoursSummaryCard extends StatelessWidget {
  final LogbookSummary summary;
  const _HoursSummaryCard({required this.summary});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flight_rounded,
                  color: AppColors.accent, size: 18),
              const SizedBox(width: 8),
              Text(
                'TOTAL FLIGHT TIME',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                summary.totalHours.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'hours',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Last flight: ${AppDateUtils.formatDate(summary.lastFlight)}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hours Breakdown ────────────────────────────────────────────────────────────
class _HoursBreakdown extends StatelessWidget {
  final LogbookSummary summary;
  const _HoursBreakdown({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HoursCard(
            label: 'Dual',
            hours: summary.dualHours,
            icon: Icons.people_rounded,
            color: AppColors.info,
            percent: summary.totalHours > 0
                ? summary.dualHours / summary.totalHours
                : 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _HoursCard(
            label: 'Solo',
            hours: summary.soloHours,
            icon: Icons.person_rounded,
            color: AppColors.success,
            percent: summary.totalHours > 0
                ? summary.soloHours / summary.totalHours
                : 0,
          ),
        ),
      ],
    );
  }
}

class _HoursCard extends StatelessWidget {
  final String label;
  final double hours;
  final IconData icon;
  final Color color;
  final double percent;

  const _HoursCard({
    required this.label,
    required this.hours,
    required this.icon,
    required this.color,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.subtitle
                    .copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${hours.toStringAsFixed(1)}h',
            style: AppTextStyles.heading2.copyWith(color: color),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 5,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(percent * 100).toStringAsFixed(0)}% of total',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Recent Flights ─────────────────────────────────────────────────────────────
class _RecentFlightsSection extends StatelessWidget {
  final List<LogbookEntry> entries;
  const _RecentFlightsSection({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RECENT FLIGHTS',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        ...entries.map((entry) => _LogbookEntryCard(entry: entry)),
      ],
    );
  }
}

class _LogbookEntryCard extends StatelessWidget {
  final LogbookEntry entry;
  const _LogbookEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.flight_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.lesson,
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateUtils.formatDate(entry.date),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Text(
                  '${entry.duration.toStringAsFixed(1)}h',
                  style: AppTextStyles.badge
                      .copyWith(color: AppColors.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              _EntryDetail(
                icon: Icons.airplanemode_active_rounded,
                value: entry.aircraft,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _EntryDetail(
                  icon: Icons.route_rounded,
                  value: entry.route,
                ),
              ),
              if (entry.isDraft)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppColors.warning.withOpacity(0.3)),
                  ),
                  child: Text(
                    'DRAFT',
                    style: AppTextStyles.badge
                        .copyWith(color: AppColors.warning),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryDetail extends StatelessWidget {
  final IconData icon;
  final String value;

  const _EntryDetail({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}