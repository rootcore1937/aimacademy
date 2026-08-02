import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand gradient used across AIM Academy landing sections.
const LinearGradient kAccentGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4338CA), Color(0xFF7E22CE)],
);

/// Default landing page background colour — light frost.
const Color kBrandBackground = Color(0xFFE6EAF8);

/// Dark text on light landing surfaces (strong contrast on frost background).
const Color kTextPrimary = Color(0xFF0F172A);
const Color kTextSecondary = Color(0xFF334155);
const Color kTextMuted = Color(0xFF475569);

/// Consistent padding used by [SectionWrapper].
const EdgeInsets kSectionPadding = EdgeInsets.fromLTRB(18, 8, 18, 8);

/// Wraps a landing section with standard outer padding.
class SectionWrapper extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionWrapper({
    super.key,
    required this.child,
    this.padding = kSectionPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(padding: padding, child: child);
  }
}

/// Glassmorphism card used across landing sections.
///
/// Performance note: uses a translucent fill + border + shadow instead of a
/// [BackdropFilter] blur. The landing page runs an auto-advancing full-screen
/// slideshow behind these cards; a blur there would force a full-screen
/// recomposite every frame and tank FPS.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double opacity;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(20),
    this.opacity = 0.6,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E293B).withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Section header with a gradient accent bar, icon tile and title.
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: kAccentGradient,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: kAccentGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  color: kTextPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            color: kTextSecondary,
            fontSize: 13.5,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

/// Standard landing section — a glass panel with a header and body.
class LandingSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const LandingSection({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.6,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(icon: icon, title: title, subtitle: subtitle),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// Small gradient chip used for subject / tag lists.
class GradientChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const GradientChip({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: kAccentGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic info tile with a gradient icon and title + description.
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: 0.6,
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: kAccentGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: Colors.white, size: 23),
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
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: GoogleFonts.poppins(
                    color: kTextMuted,
                    fontSize: 12,
                    height: 1.5,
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

/// Splits a list into rows of [perRow] items.
List<List<T>> chunk<T>(List<T> items, int perRow) {
  final rows = <List<T>>[];
  for (var i = 0; i < items.length; i += perRow) {
    final end = i + perRow > items.length ? items.length : i + perRow;
    rows.add(items.sublist(i, end));
  }
  return rows;
}

