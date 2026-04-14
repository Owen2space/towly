import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Trip status badge with color coding
class StatusBadge extends StatelessWidget {
  final String status;
  final bool showDot;

  const StatusBadge({super.key, required this.status, this.showDot = true});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.color.withOpacity(0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: config.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getConfig(String status) {
    switch (status.toLowerCase()) {
      case 'searching':
        return _StatusConfig(AppTheme.warning, 'Searching...');
      case 'assigned':
        return _StatusConfig(AppTheme.neonBlue, 'Assigned');
      case 'on_the_way':
        return _StatusConfig(AppTheme.neonPurple, 'On the Way');
      case 'arrived':
        return _StatusConfig(AppTheme.neonGreen, 'Arrived');
      case 'in_progress':
        return _StatusConfig(AppTheme.neonBlue, 'In Progress');
      case 'completed':
        return _StatusConfig(AppTheme.success, 'Completed');
      case 'cancelled':
        return _StatusConfig(AppTheme.error, 'Cancelled');
      case 'online':
        return _StatusConfig(AppTheme.neonGreen, 'Online');
      case 'offline':
        return _StatusConfig(AppTheme.textMuted, 'Offline');
      default:
        return _StatusConfig(AppTheme.textSecondary, status);
    }
  }
}

class _StatusConfig {
  final Color color;
  final String label;
  const _StatusConfig(this.color, this.label);
}

/// Star rating widget
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final bool interactive;
  final ValueChanged<double>? onRatingChanged;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 20,
    this.interactive = false,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final filled = index < rating.floor();
        final half = !filled && index < rating;

        return GestureDetector(
          onTap: interactive ? () => onRatingChanged?.call(index + 1.0) : null,
          child: Icon(
            filled
                ? Icons.star_rounded
                : half
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            color: AppTheme.warning,
            size: size,
          ),
        );
      }),
    );
  }
}
