import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_widgets.dart';
import '../core/config/app_config.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Settings',
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // App Info
                    GlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.cardBackground
                                  .withValues(alpha: 0.12),
                            ),
                            child: Image.asset(
                              'assets/my-logo.png',
                              width: 48,
                              height: 48,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'AIM Academy',
                            style: GoogleFonts.poppins(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Version 1.0.0',
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Development Mode
                    _SettingsTile(
                      icon: Icons.build_outlined,
                      title: 'Development Mode',
                      subtitle: AppConfig.developmentMode ? 'Enabled' : 'Disabled',
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppConfig.developmentMode
                              ? const Color(0xFF22C55E).withValues(alpha: 0.2)
                              : AppColors.accentPink.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AppConfig.developmentMode ? 'ON' : 'OFF',
                          style: GoogleFonts.poppins(
                            color: AppConfig.developmentMode
                                ? const Color(0xFF22C55E)
                                : AppColors.accentPink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Dev Admin ID
                    if (AppConfig.developmentMode)
                      _SettingsTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'Dev Admin ID',
                        subtitle: 'ID: ${AppConfig.devAdminId}',
                      ),
                    if (AppConfig.developmentMode)
                      const SizedBox(height: 12),

                    // Academy Info
                    _SettingsTile(
                      icon: Icons.info_outlined,
                      title: 'Academy Info',
                      subtitle: 'Learn • Grow • Achieve',
                    ),
                    const SizedBox(height: 12),

                    // Contact
                    _SettingsTile(
                      icon: Icons.mail_outlined,
                      title: 'Contact Support',
                      subtitle: 'support@aimacademy.edu',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.onGradient, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}
