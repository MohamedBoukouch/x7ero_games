import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x7ero_games/app/modules/Onboarding/pages/first_splash_view.dart';
import 'package:x7ero_games/app/modules/Onboarding/pages/splash_notification_screen.dart';
import 'package:x7ero_games/app/modules/Onboarding/pages/splash_welcome_screen.dart';

import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Pages
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: const [
                  SplashWelcomeScreen(),
                  SplashNotificationScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
