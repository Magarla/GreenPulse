
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      'icon': Icons.eco_rounded,
      'title': 'Monitor Your Garden',
      'description':
      'Keep track of soil moisture, temperature and humidity. '
          'Understand your garden health with smart monitoring.',
      'color': const Color(0xFFE8F5E9),
    },
    {
      'icon': Icons.water_drop_rounded,
      'title': 'Automatic Watering',
      'description':
      'Give your plants the right amount of water. '
          'Configure intelligent irrigation based on soil moisture.',
      'color': const Color(0xFFE3F2FD),
    },
    {
      'icon': Icons.phone_android_rounded,
      'title': 'Control From Anywhere',
      'description':
      'Manage your sprinkler system remotely and stay '
          'connected with your garden through one application.',
      'color': const Color(0xFFF1F8E9),
    },
  ];

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, screenConstraints) {
            final isSmallScreen =
                screenConstraints.maxHeight < 600;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(height: isSmallScreen ? 4 : 15),

                  // Header
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.eco_rounded,
                            color: AppColors.primary,
                            size: 27,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SMART GARDEN',
                            style: AppTextStyles.title.copyWith(
                              color: AppColors.primary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: widget.onFinished,
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Onboarding pages
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: pages.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final page = pages[index];

                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final availableHeight =
                                constraints.maxHeight;

                            final imageHeight =
                            (availableHeight * 0.38)
                                .clamp(90.0, 240.0)
                                .toDouble();

                            final circleSize =
                            (imageHeight * 0.68)
                                .clamp(60.0, 165.0)
                                .toDouble();

                            final iconSize =
                            (imageHeight * 0.42)
                                .clamp(40.0, 105.0)
                                .toDouble();

                            final compact =
                                availableHeight < 350;

                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: availableHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    // Illustration
                                    Container(
                                      height: imageHeight,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: page['color'],
                                        borderRadius:
                                        BorderRadius.circular(35),
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            height: circleSize,
                                            width: circleSize,
                                            decoration:
                                            const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          Icon(
                                            page['icon'],
                                            size: iconSize,
                                            color: AppColors.primary,
                                          ),
                                          Positioned(
                                            top: 15,
                                            right: 20,
                                            child: Icon(
                                              Icons.auto_awesome,
                                              color:
                                              AppColors.secondary,
                                              size: compact ? 20 : 30,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(
                                      height: compact ? 12 : 30,
                                    ),

                                    // Title
                                    Text(
                                      page['title'],
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.heading
                                          .copyWith(
                                        fontSize: compact ? 21 : 25,
                                      ),
                                    ),

                                    SizedBox(
                                      height: compact ? 8 : 16,
                                    ),

                                    // Description
                                    Text(
                                      page['description'],
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.subtitle
                                          .copyWith(
                                        fontSize: compact ? 12 : 14,
                                        height: compact ? 1.4 : 1.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Page indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      pages.length,
                          (index) {
                        final selected = currentPage == index;

                        return AnimatedContainer(
                          duration:
                          const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          height: 8,
                          width: selected ? 28 : 8,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.secondary,
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 12 : 30),

                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: nextPage,
                      child: Text(
                        currentPage == pages.length - 1
                            ? 'Get Started'
                            : 'Continue',
                        style: AppTextStyles.button,
                      ),
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 8 : 25),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
