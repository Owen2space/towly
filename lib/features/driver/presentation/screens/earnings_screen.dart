import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/fare_calculator.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Driver earnings dashboard
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final earnings = MockData.weeklyEarnings;
    final totalWeek = earnings.fold(0.0, (sum, e) => sum + (e['amount'] as double));
    final totalTrips = earnings.fold(0, (sum, e) => sum + (e['trips'] as int));
    final maxAmount = earnings.map((e) => e['amount'] as double).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  NeonIconButton(
                    icon: Icons.arrow_back_ios_rounded,
                    onPressed: () => context.pop(),
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  const Text('Earnings',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Total earnings card
                    NeonGlassCard(
                      glowColor: AppTheme.neonGreen,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Text('This Week',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppTheme.textSecondary)),
                          const SizedBox(height: 8),
                          Text(FareCalculator.format(totalWeek),
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 36, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
                          const SizedBox(height: 4),
                          Text('$totalTrips trips completed',
                              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.95, 0.95)),

                    const SizedBox(height: 20),

                    // Stats row
                    Row(
                      children: [
                        Expanded(
                          child: GlassContainer(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.trending_up_rounded, color: AppTheme.neonBlue, size: 24),
                                const SizedBox(height: 8),
                                Text(FareCalculator.format(totalWeek / 7),
                                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                const Text('Daily Avg', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GlassContainer(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.route_rounded, color: AppTheme.neonPurple, size: 24),
                                const SizedBox(height: 8),
                                Text(FareCalculator.format(totalWeek / totalTrips),
                                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                const Text('Per Trip Avg', style: TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ).animate(delay: 150.ms).fadeIn(),

                    const SizedBox(height: 20),

                    // Bar chart
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Daily Breakdown',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 120,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: earnings.map((day) {
                                final amount = day['amount'] as double;
                                final trips = day['trips'] as int;
                                final barHeight = (amount / maxAmount) * 100;
                                final isToday = day['day'] == 'Sun';

                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text('$trips',
                                            style: TextStyle(fontFamily: 'Poppins', fontSize: 9,
                                                color: isToday ? AppTheme.neonGreen : AppTheme.textMuted)),
                                        const SizedBox(height: 2),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 800),
                                          height: barHeight,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                              colors: isToday
                                                  ? [AppTheme.neonGreen, AppTheme.neonGreen.withOpacity(0.6)]
                                                  : [AppTheme.neonBlue.withOpacity(0.6), AppTheme.neonBlue.withOpacity(0.3)],
                                            ),
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: isToday
                                                ? [BoxShadow(color: AppTheme.neonGreen.withOpacity(0.3), blurRadius: 8)]
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(day['day'] as String,
                                            style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                                                color: isToday ? AppTheme.neonGreen : AppTheme.textMuted,
                                                fontWeight: isToday ? FontWeight.w600 : FontWeight.w400)),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 200.ms).fadeIn(),

                    const SizedBox(height: 20),

                    // Daily breakdown list
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Details',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          const SizedBox(height: 12),
                          ...earnings.reversed.map((day) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36, height: 36,
                                    decoration: BoxDecoration(
                                      color: AppTheme.neonBlue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(day['day'] as String,
                                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.neonBlue)),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${day['trips']} trips',
                                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                                        Text('Avg ${FareCalculator.format((day['amount'] as double) / (day['trips'] as int))} per trip',
                                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 11, color: AppTheme.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  Text(FareCalculator.format(day['amount'] as double),
                                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.neonGreen)),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ).animate(delay: 250.ms).fadeIn(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
