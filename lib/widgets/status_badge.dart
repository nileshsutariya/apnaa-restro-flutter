import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.fromStatus(String status) {
    final s = status.toLowerCase();
    switch (s) {
      case 'paid':
      case 'completed':
      case 'in':
      case 'active':
        return StatusBadge(
          label: status.toUpperCase(),
          color: AppColors.restroGreenDarkMode,
          backgroundColor: AppColors.restroGreen10,
        );
      case 'preparing':
      case 'low':
      case 'booked':
      case 'pending':
        return StatusBadge(
          label: status.toUpperCase(),
          color: AppColors.restroAmber,
          backgroundColor: AppColors.restroYellow.withOpacity(0.35),
        );
      case 'cancelled':
      case 'out':
      case 'wastage':
        return StatusBadge(
          label: status.toUpperCase(),
          color: AppColors.restroRedDark,
          backgroundColor: AppColors.restroRedBg,
        );
      default:
        return StatusBadge(
          label: status.toUpperCase(),
          color: AppColors.restroTextLight,
          backgroundColor: AppColors.restroGrayLight,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
