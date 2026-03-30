import 'package:flutter/material.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/curved_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new,
                color: Colors.white, size: 20),
          ),
        ),
        title: Text(
          AppLocalizations.of(context)!.translate('about_us'),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Header Background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHeader(
              height: 280,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 90,
                        height: 90,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.translate('app_title'),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    Text(
                      "${AppLocalizations.of(context)!.translate('version')} 1.0.0",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Content
          Padding(
            padding: const EdgeInsets.only(top: 240),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // About Section
                  _buildInfoCard(
                    context: context,
                    icon: Icons.info_outline_rounded,
                    title: AppLocalizations.of(context)!.translate('about_us'),
                    content: AppLocalizations.of(context)!
                        .translate('about_us_subtitle'),
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 16),

                  // Mission Section
                  _buildInfoCard(
                    context: context,
                    icon: Icons.flag_outlined,
                    title: AppLocalizations.of(context)!
                        .translate('mission_title'),
                    content: AppLocalizations.of(context)!
                        .translate('mission_content'),
                    color: AppColors.secondary,
                  ),
                  const SizedBox(height: 16),

                  // Vision Section
                  _buildInfoCard(
                    context: context,
                    icon: Icons.visibility_outlined,
                    title:
                        AppLocalizations.of(context)!.translate('vision_title'),
                    content: AppLocalizations.of(context)!
                        .translate('vision_content'),
                    color: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(height: 16),

                  // Features Section
                  _buildInfoCard(
                    context: context,
                    icon: Icons.star_outline_rounded,
                    title: AppLocalizations.of(context)!
                        .translate('features_title'),
                    content: AppLocalizations.of(context)!
                        .translate('features_content'),
                    color: const Color(0xFF10B981),
                  ),
                  const SizedBox(height: 32),

                  // Copyright
                  Text(
                    AppLocalizations.of(context)!.translate('copyright'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textGrey,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 0), // Adjust if needed
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textDark,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                  height: 1.8,
                ),
          ),
        ],
      ),
    );
  }
}
