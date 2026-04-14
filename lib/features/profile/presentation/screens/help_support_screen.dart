import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/glass_container.dart';
import '../../../../widgets/neon_button.dart';

/// Help & Support Screen
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const Text('Help & Support',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 20,
                          fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Contact Support
                    NeonGlassCard(
                      glowColor: AppTheme.neonBlue,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.headset_mic_rounded,
                              color: AppTheme.neonBlue, size: 48),
                          const SizedBox(height: 12),
                          const Text('Need Help?',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 18,
                                  fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          const SizedBox(height: 6),
                          const Text('Our support team is here 24/7',
                              style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
                                  color: AppTheme.textSecondary)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: NeonButton(
                                  label: 'Call Us',
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Calling ${AppConstants.supportPhone}'),
                                      ),
                                    );
                                  },
                                  icon: Icons.phone_rounded,
                                  color: AppTheme.neonGreen,
                                  height: 48,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: NeonButton(
                                  label: 'Chat',
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Opening chat...')),
                                    );
                                  },
                                  icon: Icons.chat_rounded,
                                  color: AppTheme.neonBlue,
                                  height: 48,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.95, 0.95)),

                    const SizedBox(height: 24),

                    // FAQ Section
                    const Text('Frequently Asked Questions',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 150.ms).fadeIn(),

                    const SizedBox(height: 12),

                    ..._faqs.asMap().entries.map((entry) {
                      return _FAQCard(
                        question: entry.value['question']!,
                        answer: entry.value['answer']!,
                      ).animate(delay: Duration(milliseconds: 200 + entry.key * 50)).fadeIn();
                    }),

                    const SizedBox(height: 24),

                    // Quick Actions
                    const Text('Quick Actions',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 15,
                            fontWeight: FontWeight.w600, color: AppTheme.textPrimary))
                        .animate(delay: 400.ms).fadeIn(),

                    const SizedBox(height: 12),

                    GlassContainer(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          _buildActionItem(
                            icon: Icons.report_problem_rounded,
                            title: 'Report an Issue',
                            subtitle: 'Let us know about any problems',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening issue report form')),
                              );
                            },
                            color: AppTheme.warning,
                          ),
                          _divider(),
                          _buildActionItem(
                            icon: Icons.feedback_rounded,
                            title: 'Send Feedback',
                            subtitle: 'Share your thoughts with us',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening feedback form')),
                              );
                            },
                            color: AppTheme.neonPurple,
                          ),
                          _divider(),
                          _buildActionItem(
                            icon: Icons.article_rounded,
                            title: 'Help Center',
                            subtitle: 'Browse articles and guides',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening help center')),
                              );
                            },
                            color: AppTheme.neonBlue,
                          ),
                        ],
                      ),
                    ).animate(delay: 450.ms).fadeIn(),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: (color ?? AppTheme.neonBlue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color ?? AppTheme.neonBlue, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
              fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
              color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          color: AppTheme.textMuted, size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _divider() {
    return const Divider(color: AppTheme.darkBorder, height: 1, indent: 70, endIndent: 16);
  }

  static final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I request a tow truck?',
      'answer': 'Tap the "Request Tow Truck" button on the home screen, enter your destination, and confirm your booking. A nearby driver will be assigned to you.',
    },
    {
      'question': 'What payment methods are accepted?',
      'answer': 'We accept Cash and M-Pesa payments. You can select your preferred payment method during booking.',
    },
    {
      'question': 'How is the fare calculated?',
      'answer': 'Fares are based on distance (KES 150/km) plus a base fare of KES 500 and a service fee of KES 50. Minimum fare is KES 800.',
    },
    {
      'question': 'Can I cancel a ride?',
      'answer': 'Yes, you can cancel before the driver arrives. Cancellation fees may apply if the driver is already on the way.',
    },
    {
      'question': 'How do I become a driver?',
      'answer': 'Select "I\'m a tow driver" on the role selection screen, complete the registration process with your vehicle and license details, and wait for approval.',
    },
  ];
}

class _FAQCard extends StatefulWidget {
  final String question;
  final String answer;

  const _FAQCard({required this.question, required this.answer});

  @override
  State<_FAQCard> createState() => _FAQCardState();
}

class _FAQCardState extends State<_FAQCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppTheme.neonBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.help_outline_rounded,
                color: AppTheme.neonBlue, size: 16),
          ),
          title: Text(widget.question,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
          trailing: Icon(
            _isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: AppTheme.textSecondary,
          ),
          onExpansionChanged: (expanded) => setState(() => _isExpanded = expanded),
          children: [
            Text(widget.answer,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12,
                    color: AppTheme.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
