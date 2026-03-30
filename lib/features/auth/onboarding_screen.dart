import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/curved_header.dart';
import '../../core/widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      "image": "assets/images/onboarding_recycle.png",
      "title": "تخلص من الأدوية بآمان",
      "body":
          "ساعدنا في حماية البيئة من خلال التخلص الآمن من الأدوية منتهية الصلاحية."
    },
    {
      "image": "assets/images/onboarding_rewards.png",
      "title": "اكسب نقاط مكافآت",
      "body": "كل طلب تسلمه سيعطيك نقاط مكافآت يمكنك استبدالها لاحقًا."
    },
    {
      "image": "assets/images/onboarding_driver.png",
      "title": "سهولة وخصوصية",
      "body": "خطوات بسيطة وسريعة لطلب استلام الأدوية من منزلك."
    },
  ];

  void _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Curved Header Background (Static)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CurvedHeader(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Container(), // Just the gradient background
            ),
          ),

          // 2. Page Content
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildPageContent(index);
                  },
                ),
              ),

              // 3. Bottom Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Column(
                  children: [
                    // Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 32 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? AppColors.primary
                                : AppColors.inputBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Button
                    CustomButton(
                      text: _currentPage == _pages.length - 1
                          ? "ابدأ الآن"
                          : "الـتـالـي",
                      onPressed: _currentPage == _pages.length - 1
                          ? _finishOnboarding
                          : () => _controller.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(int index) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Image Area (Inside Curved Header)
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Image.asset(
                _pages[index]['image']!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        const SizedBox(height: 40),

        // Text Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Text(
                _pages[index]['title']!,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                _pages[index]['body']!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textGrey,
                      height: 1.6,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
