import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'shared_widgets.dart';

/// Academic programs offered by the school.
class ProgramsSection extends StatelessWidget {
  const ProgramsSection({super.key});

  final List<(IconData, String, String)> _programs = const [
    (Icons.child_care_rounded, 'Pre-Primary', 'Play-based learning, phonics and motor skills for ages 3–5.'),
    (Icons.emoji_objects_rounded, 'Primary (I–V)', 'Strong foundations in language, math, science and values.'),
    (Icons.school_rounded, 'Middle (VI–VIII)', 'Deeper subjects, coding, projects and critical thinking.'),
    (Icons.workspace_premium_rounded, 'Secondary (IX–XII)', 'Board-focused preparation with career guidance and coaching.'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.menu_book_rounded,
      title: 'Programs & Curriculum',
      subtitle: 'A complete academic journey from early years to senior secondary.',
      child: Column(
        children: [
          for (final (icon, title, text) in _programs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InfoTile(icon: icon, title: title, text: text),
            ),
        ],
      ),
    );
  }
}

/// Key subjects taught at the school.
class CurriculumSection extends StatelessWidget {
  const CurriculumSection({super.key});

  final List<(IconData, String)> _subjects = const [
    (Icons.calculate_rounded, 'Mathematics'),
    (Icons.science_rounded, 'Science'),
    (Icons.translate_rounded, 'English'),
    (Icons.public_rounded, 'Social Studies'),
    (Icons.computer_rounded, 'Computer Science'),
    (Icons.language_rounded, 'Second Language'),
    (Icons.palette_rounded, 'Art & Craft'),
    (Icons.sports_soccer_rounded, 'Physical Education'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.school_rounded,
      title: 'What Students Learn',
      subtitle: 'A balanced curriculum that blends academics, creativity and fitness.',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (icon, label) in _subjects)
            GradientChip(icon: icon, label: label),
        ],
      ),
    );
  }
}

/// Campus facilities grid.
class FacilitiesSection extends StatelessWidget {
  const FacilitiesSection({super.key});

  final List<(IconData, String)> _facilities = const [
    (Icons.videocam_rounded, 'Smart Classrooms'),
    (Icons.biotech_rounded, 'Science Labs'),
    (Icons.computer_rounded, 'Computer Lab'),
    (Icons.local_library_rounded, 'Library'),
    (Icons.stadium_rounded, 'Sports Ground'),
    (Icons.palette_rounded, 'Arts Studio'),
    (Icons.directions_bus_rounded, 'Transport'),
    (Icons.restaurant_rounded, 'Cafeteria'),
    (Icons.medical_services_rounded, 'Infirmary'),
    (Icons.theaters_rounded, 'Auditorium'),
    (Icons.security_rounded, 'Secure Campus'),
    (Icons.wifi_rounded, 'Wi-Fi Enabled'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.apartment_rounded,
      title: 'World-Class Facilities',
      subtitle: 'A safe, modern campus designed for learning and growth.',
      child: Column(
        children: [
          for (final row in chunk(_facilities, 3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (var j = 0; j < 3; j++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: j == 0 ? 0 : 8),
                        child: j < row.length
                            ? _FacilityTile(
                                icon: row[j].$1,
                                label: row[j].$2,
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

class _FacilityTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FacilityTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.45,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF6366F1), size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

