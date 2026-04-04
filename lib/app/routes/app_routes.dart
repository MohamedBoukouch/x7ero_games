part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const FIRST_SPLASH = _Paths.FIRST_SPLASH;
  static const ONBOARDING = _Paths.ONBOARDING;
  static const HOME = _Paths.HOME;
  static const FAVORITE = _Paths.FAVORITE;
}

abstract class _Paths {
  _Paths._();
  static const FIRST_SPLASH = '/first-splash';
  static const ONBOARDING = '/onboarding';
  static const HOME = '/home';
  static const FAVORITE = '/favorite';
}
