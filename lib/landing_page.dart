import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'screens/landing/admissions_section.dart';
import 'screens/landing/life_section.dart';
import 'screens/landing/programs_section.dart';
import 'screens/landing/school_info_section.dart';
import 'screens/landing/shared_widgets.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();

  final List<String> images = [
    'assets/slide1.jpg',
    'assets/slide2.jpg',
    'assets/slide3.jpg',
    'assets/slide4.jpg',
    'assets/slide5.jpg',
    'assets/slide6.jpg',
  ];

  int currentPage = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      currentPage = (currentPage + 1) % images.length;
      _controller.animateToPage(
        currentPage,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBrandBackground,
      body: Stack(
        children: [
          // Full-screen image slideshow background
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => currentPage = i),
              itemBuilder: (_, i) => Image.asset(images[i], fit: BoxFit.cover),
            ),
          ),

          // Light frost overlay
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xB3FFFFFF),
                    Color(0xE6FFFFFF),
                    Color(0xFFFFFFFF),
                  ],
                  stops: [0.0, 0.45, 0.75],
                ),
              ),
            ),
          ),

          // Scrollable content
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // ── Hero section ──────────────────────────────────────
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 420,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Floating logo glass pill
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          borderRadius: 50,
                          opacity: 0.5,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset('assets/my-logo.png', width: 100, fit: BoxFit.contain),
                              const SizedBox(width: 10),
                              Text(
                                'AIM Academy',
                                style: GoogleFonts.poppins(
                                  color: kTextPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 26),

                        Text(
                          'Learn.\nGrow.\nAchieve.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: kTextPrimary,
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Quality education for every child',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: kTextSecondary,
                            fontSize: 13.5,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Hero CTA buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            children: [
                              Expanded(
                                child: _HeroButton(
                                  label: 'Login',
                                  icon: Icons.login_rounded,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const LoginPage(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _HeroButton(
                                  label: 'Create Account',
                                  icon: Icons.person_add_rounded,
                                  secondary: true,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const RegisterPage(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 26),

                        SmoothPageIndicator(
                          controller: _controller,
                          count: images.length,
                          effect: const WormEffect(
                            activeDotColor: Color(0xFF6366F1),
                            dotColor: Color(0x336366F1),
                            dotHeight: 7,
                            dotWidth: 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Stats row ────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    child: Row(
                      children: [
                        _statCard('1200+', 'Students'),
                        const SizedBox(width: 12),
                        _statCard('98%', 'Pass Rate'),
                        const SizedBox(width: 12),
                        _statCard('50+', 'Teachers'),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
                    child: Row(
                      children: [
                        _statCard('15+', 'Years'),
                        const SizedBox(width: 12),
                        _statCard('25+', 'Trophies'),
                        const SizedBox(width: 12),
                        _statCard('10k+', 'Books'),
                      ],
                    ),
                  ),
                ),

                // ── About the school ──────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: WelcomeSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Core values ──────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: ValuesSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Programs & curriculum ────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: ProgramsSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Subjects ─────────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: CurriculumSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Facilities ───────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: FacilitiesSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Why choose us ────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: WhyChooseSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Achievements ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: AchievementsSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Campus life ──────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: CampusLifeSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Testimonials ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: TestimonialsSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Admissions & CTA ─────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: AdmissionsSection()),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                // ── Contact ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: const SectionWrapper(child: ContactSection()),
                ),

                // ── Footer ───────────────────────────────────────────
                const SliverToBoxAdapter(child: FooterSection()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Expanded(
      child: GlassCard(
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(vertical: 16),
        opacity: 0.45,
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
              ).createShader(b),
              child: Text(
                value,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: kTextMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hero call-to-action button.
class _HeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool secondary;

  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: secondary ? null : kAccentGradient,
          color: secondary ? Colors.white.withValues(alpha: 0.5) : null,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: secondary ? 0.6 : 0),
            width: 1.2,
          ),
          boxShadow: secondary
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF4F46E5).withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
