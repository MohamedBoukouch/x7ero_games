import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:x7ero_games/app/data/ads/adsmanager.dart';
import 'package:x7ero_games/app/modules/home/pages/favorites_service.dart';
import 'app/routes/app_pages.dart';
import 'package:timezone/data/latest.dart' as tz;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  // Mark device as test first
  await MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(testDeviceIds: ['6877926149710223']),
  );

  // Initialize MobileAds
  await MobileAds.instance.initialize();

  // Favorites service
  await Get.putAsync<FavoritesService>(
    () => FavoritesService().init(),
    permanent: true,
  );

  // Ads manager
  await Get.putAsync<AdsManager>(() => AdsManager().init(), permanent: true);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    GetMaterialApp(
      title: 'X7ERO Games',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'ComicRelief',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7C3AED),
          secondary: Color(0xFFEC4899),
          surface: Color(0xFF16162A),
          background: Color(0xFF0D0D14),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0D14),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
