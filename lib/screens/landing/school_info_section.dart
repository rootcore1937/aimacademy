import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'shared_widgets.dart';

/// About the school + mission & vision.
class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.school_rounded,
      title: 'Welcome to AIM Academy',
      subtitle: 'A trusted name in education, shaping bright futures since 2009.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            opacity: 0.45,
            borderRadius: 18,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our Story',
                  style: GoogleFonts.poppins(
                    color: kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Founded in 2009, AIM Academy has grown into one of the region\u2019s most '
                  'trusted institutions, nurturing over 1,200 students from Pre-Primary to '
                  'Secondary. We blend a rigorous academic curriculum with modern teaching '
                  'methods, technology-enabled classrooms and a caring community that helps '
                  'every child discover and reach their full potential.',
                  style: GoogleFonts.poppins(
                    color: kTextSecondary,
                    fontSize: 13.5,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ValueCard(
                  icon: Icons.track_changes_rounded,
                  title: 'Our Mission',
                  text: 'Quality, values-based education that inspires curiosity and confidence.',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ValueCard(
                  icon: Icons.visibility_rounded,
                  title: 'Our Vision',
                  text: 'A centre of excellence shaping responsible, innovative global citizens.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _ValueCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.45,
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF818CF8), size: 24),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: kTextMuted,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Core values grid.
class ValuesSection extends StatelessWidget {
  const ValuesSection({super.key});

  final List<(IconData, String, String)> _values = const [
    (Icons.stars_rounded, 'Excellence', 'High standards in everything we do.'),
    (Icons.verified_user_rounded, 'Integrity', 'Honesty and strong moral values.'),
    (Icons.lightbulb_rounded, 'Innovation', 'Creative, future-ready thinking.'),
    (Icons.favorite_rounded, 'Compassion', 'Care and respect for everyone.'),
    (Icons.shield_rounded, 'Discipline', 'Responsibility and self-control.'),
    (Icons.auto_stories_rounded, 'Learning', 'Curiosity that never stops growing.'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.diamond_rounded,
      title: 'Our Core Values',
      subtitle: 'The principles that guide everything we teach and do.',
      child: Column(
        children: [
          for (final row in chunk(_values, 2))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _ValueTile(
                        icon: row[i].$1,
                        title: row[i].$2,
                        text: row[i].$3,
                      ),
                    ),
                  ],
                  if (row.length == 1) const Expanded(child: SizedBox()),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ValueTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _ValueTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.45,
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: kAccentGradient,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: kTextMuted,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

