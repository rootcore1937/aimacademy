import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../login_page.dart';
import '../register_page.dart';
import 'shared_widgets.dart';

/// Admissions process & call-to-action.
class AdmissionsSection extends StatelessWidget {
  const AdmissionsSection({super.key});

  final List<(IconData, String, String)> _steps = const [
    (Icons.assignment_rounded, 'Apply Online', 'Submit the registration form with student details.'),
    (Icons.assessment_rounded, 'Assessment', 'A simple entrance assessment and parent interaction.'),
    (Icons.folder_shared_rounded, 'Documents', 'Verify and submit the required documents.'),
    (Icons.celebration_rounded, 'Enrolment', 'Welcome aboard — your journey at AIM begins!'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.app_registration_rounded,
      title: 'Admissions Open · 2025–26',
      subtitle: 'Seats are limited. Follow these simple steps to join AIM Academy.',
      child: Column(
        children: [
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _StepTile(
                number: i + 1,
                icon: _steps[i].$1,
                title: _steps[i].$2,
                text: _steps[i].$3,
              ),
            ),
          const SizedBox(height: 8),
          _PrimaryButton(
            label: 'Create Account',
            icon: Icons.person_add_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              );
            },
          ),
          const SizedBox(height: 12),
          _SecondaryButton(
            label: 'Login',
            icon: Icons.login_rounded,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String text;

  const _StepTile({
    required this.number,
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
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              gradient: kAccentGradient,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: const Color(0xFF6366F1), size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: kTextPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: GoogleFonts.poppins(
                    color: kTextMuted,
                    fontSize: 11.5,
                    height: 1.45,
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

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: kAccentGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4F46E5).withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E293B).withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: kTextPrimary, size: 19),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: kTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contact details.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  final List<(IconData, String, String)> _contacts = const [
    (Icons.location_on_rounded, 'Address', '123 Knowledge Park, Education City, India'),
    (Icons.phone_rounded, 'Phone', '+91 98765 43210'),
    (Icons.email_rounded, 'Email', 'info@aimacademy.edu.in'),
    (Icons.schedule_rounded, 'Office Hours', 'Mon – Sat · 8:00 AM – 4:00 PM'),
  ];

  @override
  Widget build(BuildContext context) {
    return LandingSection(
      icon: Icons.contact_phone_rounded,
      title: 'Contact Us',
      subtitle: 'We would love to hear from you. Reach out anytime.',
      child: Column(
        children: [
          for (final (icon, title, text) in _contacts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ContactRow(icon: icon, title: title, text: text),
            ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _ContactRow({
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
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: kAccentGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: kTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: GoogleFonts.poppins(
                    color: kTextSecondary,
                    fontSize: 12.5,
                    height: 1.4,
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

/// Simple footer.
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        children: [
          Image.asset('assets/my-logo.png', width: 44),
          const SizedBox(height: 12),
          Text(
            'AIM Academy',
            style: GoogleFonts.poppins(
              color: kTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Learn • Grow • Achieve',
            style: GoogleFonts.poppins(color: kTextSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Text(
            '© 2025 AIM Academy. All rights reserved.',
            style: GoogleFonts.poppins(color: kTextMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

