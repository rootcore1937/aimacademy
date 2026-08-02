import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'shared_widgets.dart';

/// Why families choose AIM Academy.
class WhyChooseSection extends StatelessWidget {
  const WhyChooseSection({super.key});

  final List<(IconData, String, String)> _reasons = const [
    (Icons.group_rounded, 'Expert Faculty', 'Certified, caring teachers with 10+ years of experience.'),
    (Icons.trending_up_rounded, 'Proven Results', '98% board pass rate with consistent top rankers.'),
    (Icons.phone_iphone_rounded, 'Parent Portal', 'Real-time updates on attendance, grades and events.'),
    (Icons.shield_rounded, 'Safe Campus', 'CCTV-monitored, secure campus with trained support staff.'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.thumb_up_rounded,
      title: 'Why Choose AIM Academy?',
      subtitle: 'Families trust us for academic excellence and holistic care.',
      child: Column(
        children: [
          for (final (icon, title, text) in _reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoTile(icon: icon, title: title, text: text),
            ),
        ],
      ),
    );
  }
}

/// Academic achievements & results.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  final List<(IconData, String, String)> _achievements = const [
    (Icons.workspace_premium_rounded, '98% Board Pass Rate', 'Consistently among the top schools in the region.'),
    (Icons.emoji_events_rounded, '25+ Inter-School Trophies', 'Won across sports, academics and cultural events.'),
    (Icons.stars_rounded, '120+ Distinctions', 'Students scoring 90%+ in the last board exams.'),
    (Icons.military_tech_rounded, 'Olympiad Wins', 'Top ranks in science, math and coding olympiads.'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.emoji_events_rounded,
      title: 'Achievements',
      subtitle: 'Results that speak for themselves.',
      child: Column(
        children: [
          for (final row in chunk(_achievements, 2))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < 2; j++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: j == 0 ? 0 : 10),
                        child: j < row.length
                            ? _AchievementTile(
                                icon: row[j].$1,
                                title: row[j].$2,
                                text: row[j].$3,
                              )
                            : const SizedBox(),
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

class _AchievementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _AchievementTile({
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
          Icon(icon, color: const Color(0xFF9333EA), size: 22),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 13,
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

/// Clubs & activities.
class CampusLifeSection extends StatelessWidget {
  const CampusLifeSection({super.key});

  final List<(IconData, String)> _clubs = const [
    (Icons.smart_toy_rounded, 'Robotics Club'),
    (Icons.record_voice_over_rounded, 'Debate Society'),
    (Icons.sports_soccer_rounded, 'Sports Teams'),
    (Icons.music_note_rounded, 'Music & Dance'),
    (Icons.palette_rounded, 'Art & Craft'),
    (Icons.volunteer_activism_rounded, 'Community Service'),
    (Icons.biotech_rounded, 'Science Club'),
    (Icons.menu_book_rounded, 'Reading Circle'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.sports_esports_rounded,
      title: 'Campus Life & Clubs',
      subtitle: 'Beyond the classroom — explore, create and lead.',
      child: Column(
        children: [
          for (final row in chunk(_clubs, 2))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (var j = 0; j < 2; j++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: j == 0 ? 0 : 10),
                        child: j < row.length
                            ? _ClubTile(icon: row[j].$1, label: row[j].$2)
                            : const SizedBox(),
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

class _ClubTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ClubTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.45,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6366F1), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: kTextPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Testimonials from parents, students & alumni.
class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({super.key});

  final List<(String, String, String)> _quotes = const [
    ('AIM Academy has transformed my daughter\u2019s confidence. The teachers genuinely care about every child.',
        'Mrs. Sharma', 'Parent · Grade 5'),
    ('Learning here is fun! My teachers make even tough subjects exciting and easy to understand.',
        'Aarav', 'Student · Grade 10'),
    ('AIM prepared me for college and life. I still use the study habits I built here every day.',
        'Ananya', 'Alumnus · Class of 2023'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.format_quote_rounded,
      title: 'What People Say',
      subtitle: 'Kind words from our parents, students and alumni.',
      child: Column(
        children: [
          for (final (quote, name, role) in _quotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _QuoteCard(quote: quote, name: name, role: role),
            ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final String quote;
  final String name;
  final String role;

  const _QuoteCard({
    required this.quote,
    required this.name,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.45,
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded,
              color: Color(0xFF6366F1), size: 26),
          const SizedBox(height: 8),
          Text(
            quote,
            style: GoogleFonts.poppins(
              color: kTextSecondary,
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            role,
            style: GoogleFonts.poppins(
              color: kTextMuted,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

