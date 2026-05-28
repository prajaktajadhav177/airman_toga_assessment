import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool small;

  const StatusBadge({super.key, required this.status, this.small = false});

  Color get _color {
    switch (status) {
      case 'Completed':
        return AppColors.success;
      case 'In Progress':
        return AppColors.info;
      case 'Not Started':
        return AppColors.textSecondary;
      case 'Synced':
        return AppColors.synced;
      case 'Syncing':
        return AppColors.syncing;
      case 'Pending Sync':
        return AppColors.pendingSync;
      case 'Failed':
        return AppColors.failedSync;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _icon {
    switch (status) {
      case 'Completed':
        return Icons.check_circle_rounded;
      case 'In Progress':
        return Icons.timelapse_rounded;
      case 'Not Started':
        return Icons.radio_button_unchecked_rounded;
      case 'Synced':
        return Icons.cloud_done_rounded;
      case 'Syncing':
        return Icons.sync_rounded;
      case 'Pending Sync':
        return Icons.cloud_upload_outlined;
      case 'Failed':
        return Icons.cloud_off_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = small
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 5);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: _color, size: small ? 10 : 12),
          const SizedBox(width: 4),
          Text(
            status,
            style: AppTextStyles.badge.copyWith(color: _color),
          ),
        ],
      ),
    );
  }
}