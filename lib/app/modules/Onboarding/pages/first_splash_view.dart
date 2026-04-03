import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../routes/app_pages.dart';

class FirstSplashView extends StatefulWidget {
  const FirstSplashView({super.key});

  @override
  State<FirstSplashView> createState() => _FirstSplashViewState();
}

class _FirstSplashViewState extends State<FirstSplashView> {
  @override
  void initState() {
    super.initState();
    navigate();
  }

  void navigate() async {
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    bool isFirstTime = prefs.getBool('first_time') ?? true;

    if (isFirstTime) {
      Get.offAllNamed(Routes.ONBOARDING);
    } else {
      Get.offAllNamed(Routes.HOME);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B5EFC), // updated background
      body: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20), // 👈 change radius here
          child: Image.asset(
            'assets/icon_app.png',
            width: 100,
            height: 100,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
