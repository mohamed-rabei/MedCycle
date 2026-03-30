import 'package:flutter/material.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/curved_header.dart';
import '../../core/widgets/staggered_list_item.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _totalPoints = 0;
  List<dynamic> _history = [];
  List<dynamic> _badges = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPoints();
  }

  void _fetchPoints() async {
    setState(() => _isLoading = true);

    // 1. Fetch Latest Profile for total points
    final profileResponse = await ApiService.get("profile");
    // 2. Fetch Actual Points Transactions
    final transResponse = await ApiService.get("points");

    if (mounted) {
      int total = _totalPoints;
      List<dynamic> transactions = [];

      if (profileResponse['success']) {
        total = int.tryParse(
                profileResponse['data']['points']?.toString() ?? '0') ??
            0;
        _badges = profileResponse['data']['badges'] ?? [];
      }

      if (transResponse['success']) {
        transactions = transResponse['data'];
      }

      setState(() {
        _totalPoints = total;
        _history = transactions;
        _isLoading = false;
      });
    }
  }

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
          "المكافآت",
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // 1. Curved Background with Points
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHeader(
              height: 340,
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: const Icon(Icons.stars_rounded,
                          size: 60, color: Colors.amber),
                    ),
                    const SizedBox(height: 10),
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: _totalPoints),
                      duration: const Duration(seconds: 2),
                      builder: (context, value, child) {
                        return Text(
                          "$value",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1,
                              ),
                        );
                      },
                    ),
                    Text(
                      "إجمالي النقاط",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                    ),
                    if (_badges.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _badges
                            .map((b) => _buildHeaderBadge(b['type']))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 2. Content List
          Padding(
            padding: const EdgeInsets.only(top: 260),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: RefreshIndicator(
                onRefresh: () async => _fetchPoints(),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 30, 24, 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "تاريخ النقاط",
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textDark,
                                        ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.redeem,
                                            size: 16,
                                            color: AppColors.secondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          "استبدال",
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: AppColors.secondary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          _history.isEmpty
                              ? SliverToBoxAdapter(child: _buildEmptyState())
                              : SliverPadding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24),
                                  sliver: SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        return StaggeredListItem(
                                          index: index,
                                          child: _buildHistoryItem(
                                              _history[index]),
                                        );
                                      },
                                      childCount: _history.length,
                                    ),
                                  ),
                                ),
                          const SliverToBoxAdapter(child: SizedBox(height: 40)),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_task_rounded,
                color: AppColors.success, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['description'] ?? "نظام المكافآت",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  item['created_at'] != null
                      ? item['created_at'].toString().split('T')[0]
                      : 'التاريخ غير متوفر',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                "+${item['amount']}",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                "نقطة",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBadge(String type) {
    Color color;
    IconData icon;

    switch (type) {
      case 'gold':
        color = const Color(0xFFFFD700);
        icon = Icons.workspace_premium_rounded;
        break;
      case 'silver':
        color = const Color(0xFFE5E4E2);
        icon = Icons.military_tech_rounded;
        break;
      default:
        color = const Color(0xFFCD7F32);
        icon = Icons.shield_rounded;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ],
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.stars_rounded,
                size: 80, color: AppColors.textGrey.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              "لا توجد نقاط مكتسبة بعد",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              "أكمل طلبات التبرع واكسب النقاط!",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textGrey,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
