import 'package:airman_toga_assessment/features/auth/providers/notifications_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_routes.dart';

class TogaAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showNotificationBell;
  final bool showBack;

  const TogaAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showNotificationBell = true,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    final color = Theme.of(context).colorScheme.onSurface;

    return AppBar(
      title: Row(
        children: [
          if (!showBack)
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: const Icon(
                Icons.flight_takeoff_rounded,
                color: AppColors.accent,
                size: 18,
              ),
            ),
          if (!showBack) const SizedBox(width: 10),
          Text(title, style: TextStyle(color: color)),
        ],
      ),
      automaticallyImplyLeading: showBack,
      iconTheme: IconThemeData(color: color),
      actions: [
        if (showNotificationBell)
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.notifications_outlined, color: color),
                onPressed: () => context.push(AppRoutes.notifications),
              ),
              if (unread > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        if (actions != null) ...actions!,
      ],
    );
  }
}