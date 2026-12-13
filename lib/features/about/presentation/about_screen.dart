import 'package:flutter/material.dart';

import '../../../core/constants/k_colors.dart';
import '../../../core/constants/k_spacing.dart';
import '../../../core/constants/kreate_links.dart';
import '../../../core/widgets/k_glass_card.dart';
import '../../../core/widgets/k_page_container.dart';
import '../../tools/data/tools_registry.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = KColors.primaryAdaptive(context);
    final textPrimary = KColors.textPrimaryAdaptive(context);
    final textSecondary = KColors.textSecondaryAdaptive(context);

    return KPageContainer(
      appBar: AppBar(
        title: const Text('About KreateCalc+'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      child: ListView(
        padding: const EdgeInsets.all(KSpacing.md),
        children: [
          Center(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/brand/logo.png',
                    width: 80,
                    height: 80,
                    semanticLabel: 'KreateCalc+ logo',
                  ),
                ),
                const SizedBox(height: KSpacing.md),
                Text(
                  'KreateCalc+',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.1.0 · ${ToolsRegistry.allTools.length} Mathematical Tools Suite',
                  style: TextStyle(color: textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'By KreateKode · Created by RafayShhh',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KSpacing.xl),
          KGlassCard(
            padding: const EdgeInsets.all(KSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MORE THAN A CALCULATOR.',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: KSpacing.sm),
                Text(
                  'KreateCalc+ is an offline-first mathematical suite featuring ${ToolsRegistry.allTools.length} specialized tools spanning Mathematics, Calculus, Linear Algebra, Geometry, Discrete Mathematics, Statistics, Classical Physics, Engineering, Chemistry, and Financial Analysis. Engineered for local calculation without ads or accounts.',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: KSpacing.sm,
              bottom: KSpacing.sm,
            ),
            child: Text(
              'CREATOR & SOCIALS',
              style: TextStyle(
                color: primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          KGlassCard(
            padding: const EdgeInsets.all(KSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF00E5FF),
                  ),
                  title: Text(
                    'RafayShhh',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'GitHub: @rafayshhh',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => KreateLinks.launchUrlExternal(
                    context,
                    KreateLinks.github,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: Color(0xFFE1306C),
                  ),
                  title: Text(
                    'Instagram',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '@kreatekode',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => KreateLinks.launchUrlExternal(
                    context,
                    KreateLinks.instagram,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.language_rounded,
                    color: Color(0xFF00E676),
                  ),
                  title: Text(
                    'KreateKode Website',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'kreatekode.website',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => KreateLinks.launchUrlExternal(
                    context,
                    KreateLinks.website,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.shop_rounded,
                    color: Color(0xFFFFB300),
                  ),
                  title: Text(
                    'Google Play Store',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'KreateKode Developer Apps',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => KreateLinks.launchUrlExternal(
                    context,
                    KreateLinks.playStore,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.code_rounded, color: primaryColor),
                  title: Text(
                    'Source Code Repository',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'github.com/rafayshhh/kreatecalc',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () =>
                      KreateLinks.launchUrlExternal(context, KreateLinks.repo),
                ),
              ],
            ),
          ),
          const SizedBox(height: KSpacing.xxl),
        ],
      ),
    );
  }
}
