import 'package:flutter/material.dart';
import '../enums/app_enums.dart';
import '../utils/app_theme.dart';

class DetailScreen extends StatelessWidget {
  final SubjectType subject;
  const DetailScreen({super.key, required this.subject});

  IconData get _icon {
    switch (subject) {
      case SubjectType.mobileAppDev:
        return Icons.phone_iphone_rounded;
      case SubjectType.softwareReengineering:
        return Icons.architecture_rounded;
      case SubjectType.mis:
        return Icons.insights_rounded;
    }
  }

  Gradient get _bannerGradient {
    switch (subject) {
      case SubjectType.mobileAppDev:
        return AppTheme.cyanGradient;
      case SubjectType.softwareReengineering:
        return AppTheme.greenGradient;
      case SubjectType.mis:
        return AppTheme.magentaGradient;
    }
  }

  Color get _accent {
    switch (subject) {
      case SubjectType.mobileAppDev:
        return AppTheme.neonCyan;
      case SubjectType.softwareReengineering:
        return AppTheme.neonGreen;
      case SubjectType.mis:
        return AppTheme.neonMagenta;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // Banner with glowing subject icon as the placeholder image
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            iconTheme: const IconThemeData(color: Color(0xFF001318)),
            backgroundColor: _accent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: _bannerGradient),
                child: Stack(
                  children: [
                    // Subtle dark scrim at edges
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppTheme.background.withOpacity(0.45),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Decorative orbs
                    Positioned(
                      top: -40,
                      right: -40,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -30,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: AppTheme.background.withOpacity(0.25),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Icon(_icon,
                            color: const Color(0xFF001318), size: 58),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: _accent.withOpacity(0.4), width: 1),
                    ),
                    child: Text(
                      'Course · Spring 2026',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _accent,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _SectionTitle('Course Description', accent: _accent),
                  const SizedBox(height: 10),
                  Text(
                    subject.description,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.6,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Schedule
                  _SectionTitle('Schedule', accent: _accent),
                  const SizedBox(height: 12),
                  _InfoTile(
                    icon: Icons.access_time_rounded,
                    label: 'Class Timing',
                    value: subject.schedule,
                    accent: _accent,
                  ),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: subject.location,
                    accent: _accent,
                  ),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.calendar_month_rounded,
                    label: 'Duration',
                    value: '16 weeks · Mid-term & Final',
                    accent: _accent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final Color accent;
  const _SectionTitle(this.text, {required this.accent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
            boxShadow: AppTheme.glow(accent, intensity: 0.4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withOpacity(0.4), width: 1),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
