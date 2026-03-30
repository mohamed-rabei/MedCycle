import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notifications/notifications_screen.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/widgets/curved_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  String userName = "";
  int userPoints = 0;
  bool _isPointsLoading = true;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchLatestPoints();
    // ...
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? "مستخدم";
    });
  }

  Future<void> _fetchLatestPoints() async {
    setState(() => _isPointsLoading = true);
    final response = await ApiService.get("profile");
    if (response['success']) {
      final user = response['data'];
      setState(() {
        userPoints = int.tryParse(user['points']?.toString() ?? '0') ?? 0;
        _isPointsLoading = false;
      });
    } else {
      setState(() => _isPointsLoading = false);
    }
  }

  void _logout() async {
    setState(() => userName = "..."); // Subtle visual feedback

    // Optional: Call background logout (fire and forget or wait)
    await ApiService.post("logout", {});
    ApiService.clearToken();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Light Grey
      body: Stack(
        children: [
          // 1. Brand Header (Curved)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHeader(
              height: 220,
              child:
                  Container(), // Background decoration handled by CurvedHeader
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                // Top Bar (Inside Header)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!
                                    .translate('welcome'),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.8),
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userName,
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      color: Colors.white,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Actions
                      Row(
                        children: [
                          // Points Badge
                          InkWell(
                            onTap: () =>
                                Navigator.pushNamed(context, '/rewards'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.stars_rounded,
                                      color: Colors.amber, size: 18),
                                  const SizedBox(width: 6),
                                  _isPointsLoading
                                      ? const SizedBox(
                                          width: 10,
                                          height: 10,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.amber))
                                      : Text(
                                          "$userPoints",
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold),
                                        ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                           _buildHeaderButton(
                            icon: Icons.notifications_none_rounded,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildHeaderButton(
                            icon: Icons.person_outline,
                            onTap: () =>
                                Navigator.pushNamed(context, '/profile'),
                          ),
                          const SizedBox(width: 8),
                          _buildHeaderButton(
                            icon: Icons.logout_rounded,
                            onTap: _logout,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Welcome Banner (Floating Overlap)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10))
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!
                                    .translate('home_banner_title'),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: AppColors.primary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppLocalizations.of(context)!
                                    .translate('home_banner_subtitle'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.eco_rounded,
                              color: AppColors.secondary, size: 32),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Services Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      AppLocalizations.of(context)!.translate('basic_services'),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Scrollable List
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    children: [
                      _AnimatedMenuCard(
                        index: 0,
                        icon: Icons.shopping_cart_rounded,
                        title: AppLocalizations.of(context)!
                            .translate('create_request'),
                        subtitle: AppLocalizations.of(context)!
                            .translate('create_request_subtitle'),
                        route: '/create_request',
                        color: AppColors.primary,
                      ),
                      _AnimatedMenuCard(
                        index: 1,
                        icon: Icons.assignment_rounded,
                        title:
                            AppLocalizations.of(context)!.translate('requests'),
                        subtitle: AppLocalizations.of(context)!
                            .translate('track_request_subtitle'),
                        route: '/requests',
                        color: AppColors.secondary,
                      ),
                      _AnimatedMenuCard(
                        index: 2,
                        icon: Icons.auto_awesome_rounded,
                        title:
                            AppLocalizations.of(context)!.translate('rewards'),
                        subtitle: AppLocalizations.of(context)!
                            .translate('rewards_subtitle'),
                        route: '/rewards',
                        color: const Color(0xFFF59E0B),
                      ),
                      _AnimatedMenuCard(
                        index: 3,
                        icon: Icons.info_outline_rounded,
                        title:
                            AppLocalizations.of(context)!.translate('about_us'),
                        subtitle: AppLocalizations.of(context)!
                            .translate('about_us_subtitle'),
                        route: '/about',
                        color: const Color(0xFF8B5CF6),
                      ),
                      _AnimatedMenuCard(
                        index: 4,
                        icon: Icons.contact_support_rounded,
                        title: AppLocalizations.of(context)!
                            .translate('contact_us'),
                        subtitle: AppLocalizations.of(context)!
                            .translate('contact_us_subtitle'),
                        route: '/contact',
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _AnimatedMenuCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final Color color;

  const _AnimatedMenuCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.color,
  });

  @override
  State<_AnimatedMenuCard> createState() => _AnimatedMenuCardState();
}

class _AnimatedMenuCardState extends State<_AnimatedMenuCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Stagger delay
    Future.delayed(Duration(milliseconds: 200 * widget.index), () {
      if (mounted) _controller.forward();
    });

    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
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
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, widget.route),
                  borderRadius: BorderRadius.circular(24),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                widget.color.withValues(alpha: 0.1),
                                widget.color.withValues(alpha: 0.2),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child:
                              Icon(widget.icon, color: widget.color, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: AppColors.textDark,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.subtitle,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.grey, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
