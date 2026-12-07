import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OnlineStatusPill extends StatelessWidget {
  const OnlineStatusPill({
    super.key,
    required this.isOnline,
    required this.onTap,
    this.horizontalPadding = 10,
    this.verticalPadding = 3,
    this.fontSize = 12,
  });

  final bool isOnline;
  final VoidCallback onTap;
  final double horizontalPadding;
  final double verticalPadding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isOnline ? 'Tap to go offline' : 'Tap to go active',
      child: Material(
        color: isOnline ? AppColors.statusGreenSoft : AppColors.canvas,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isOnline
                    ? AppColors.statusGreen.withValues(alpha: 0.25)
                    : AppColors.line,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isOnline ? AppColors.statusGreen : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isOnline ? 'Active' : 'Offline',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: isOnline
                        ? AppColors.statusGreenDark
                        : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
