import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart' show Routes;
import '../../splash/controllers/splash_controller.dart';

class OnboardingController extends GetxController {
  final pageController = PageController();
  final currentPage = 0.obs;

  void onPageChanged(int index) => currentPage.value = index;

  void next() async {
    if (currentPage.value < 3) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip() => Get.offAllNamed(Routes.HOME);

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
