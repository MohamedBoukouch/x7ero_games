import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// ─────────────────────────────────────────────────────────────────────────
/// SETUP — pubspec.yaml:
///   flutter_local_notifications: ^18.0.0
///   permission_handler: ^11.3.0
///   shared_preferences: ^2.2.0   ← already in your project
///
/// AndroidManifest.xml (inside <manifest>):
///   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
///   <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
///   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
///
/// LOGIC:
///   User installs at 2:00 PM
///   → Notification 1 at 7:00 PM   (2PM + 5h)
///   → Notification 2 at 12:00 AM  (2PM + 10h)
///   → Notification 3 at 5:00 AM   (2PM + 15h)
///   ... and so on every 5 hours for 20 notifications (~4 days)
///   No timezone package needed — uses DateTime.now() at install moment
/// ─────────────────────────────────────────────────────────────────────────

// ── Notification Service ─────────────────────────────────────────────────────
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _scheduledKey = 'notifications_scheduled';

  // Professional marketing messages — title + body pairs
  static const List<Map<String, String>> _messages = [
    {
      'title': '🎮 Your games are waiting!',
      'body': 'Jump back in and beat your high score. Tap to play instantly.',
    },
    {
      'title': '🔥 Hot games trending right now',
      'body':
          'Don\'t miss what everyone is playing. New titles just went live!',
    },
    {
      'title': '⚡ Quick break? Perfect timing.',
      'body': '2,500+ games ready to play in seconds — no downloads needed.',
    },
    {
      'title': '🏆 Can you top the leaderboard?',
      'body':
          'Players are competing right now. Come claim your spot at the top.',
    },
    {
      'title': '🎯 Your favorites miss you!',
      'body': 'We saved your progress. One tap and you\'re back in the game.',
    },
    {
      'title': '🌟 New games just dropped!',
      'body':
          'Fresh picks are live today — explore and find your next obsession.',
    },
    {
      'title': '👾 Level up your day!',
      'body':
          'Instant fun, zero downloads. Your next adventure is one tap away.',
    },
    {
      'title': '🚀 Don\'t let boredom win!',
      'body': 'The arcade is open 24/7. Over 2,500 games waiting just for you.',
    },
    {
      'title': '💥 One tap, infinite fun!',
      'body': 'Your next high score is closer than you think. Come get it.',
    },
    {
      'title': '🎪 The game never stops!',
      'body': 'New high scores are being set right now. Are you in?',
    },
  ];

  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );
  }

  /// Request permission → if granted, schedule notifications every 5h from NOW
  Future<bool> requestAndSchedule() async {
    // Avoid double-scheduling if user comes back to this screen
    final prefs = await SharedPreferences.getInstance();
    final alreadyScheduled = prefs.getBool(_scheduledKey) ?? false;
    if (alreadyScheduled) return true;

    // ── Android 13+ notification permission ──────────────────────────────
    if (GetPlatform.isAndroid) {
      final status = await Permission.notification.request();
      if (status.isDenied || status.isPermanentlyDenied) return false;
    }

    // ── iOS permission ────────────────────────────────────────────────────
    if (GetPlatform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      if (granted != true) return false;
    }

    // Permission granted — schedule now
    await _scheduleEvery5Hours();
    await prefs.setBool(_scheduledKey, true);
    return true;
  }

  /// Schedules 20 notifications:
  ///   installTime + 5h, installTime + 10h, ..., installTime + 100h
  Future<void> _scheduleEvery5Hours() async {
    await _plugin.cancelAll();

    final installTime = DateTime.now(); // exact moment user tapped "Enable"
    final rng = Random();
    const int total = 20; // 20 × 5h = 100h ≈ 4 days of re-engagement

    for (int i = 1; i <= total; i++) {
      final scheduledAt = installTime.add(Duration(hours: 5 * i));

      // Rotate through messages, pick randomly within each cycle
      final msg = _messages[rng.nextInt(_messages.length)];

      await _plugin.zonedSchedule(
        id: i,
        title: msg['title']!,
        body: msg['body']!,
        scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'x7ero_games_channel',
            'Game Reminders',
            channelDescription: 'Friendly reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}

// ── Splash Notification Screen ───────────────────────────────────────────────
class SplashNotificationScreen extends StatefulWidget {
  const SplashNotificationScreen({super.key});

  @override
  State<SplashNotificationScreen> createState() =>
      _SplashNotificationScreenState();
}

class _SplashNotificationScreenState extends State<SplashNotificationScreen>
    with TickerProviderStateMixin {
  late AnimationController _bellController;
  late AnimationController _contentController;
  late AnimationController _buttonController;
  late AnimationController _pulseController;
  late AnimationController _ringController;

  late Animation<double> _bellBounce;
  late Animation<double> _bellSwing;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _buttonScale;
  late Animation<double> _pulse;
  late Animation<double> _ringExpand;
  late Animation<double> _ringFade;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _bellController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _bellBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bellController, curve: Curves.elasticOut),
    );

    _bellSwing = Tween<double>(begin: -0.07, end: 0.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOut,
    );
    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _contentController,
            curve: Curves.easeOutCubic,
          ),
        );

    _buttonScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.elasticOut),
    );

    _pulse = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _ringExpand = Tween<double>(
      begin: 0.5,
      end: 1.5,
    ).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));
    _ringFade = Tween<double>(
      begin: 0.6,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));

    // Staggered entrance
    _bellController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _contentController.forward();
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _buttonController.forward();
    });
  }

  @override
  void dispose() {
    _bellController.dispose();
    _contentController.dispose();
    _buttonController.dispose();
    _pulseController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  Future<void> _onEnable() async {
    setState(() => _isLoading = true);
    final svc = NotificationService();
    await svc.initialize();
    await svc.requestAndSchedule();
    _goHome();
  }

  void _goHome() => Get.offAllNamed('/home'); // ← adjust to your route

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF07060F),
      body: Stack(
        children: [
          // ── Background radial glow ─────────────────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.45),
                  radius: 0.95,
                  colors: [
                    const Color(0xFF3B1A6E).withOpacity(0.65),
                    const Color(0xFF07060F),
                  ],
                ),
              ),
            ),
          ),

          // ── Expanding ring ─────────────────────────────────────────────
          Positioned(
            top: size.height * 0.11,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _ringController,
              builder: (ctx, _) => Center(
                child: Opacity(
                  opacity: _ringFade.value,
                  child: Transform.scale(
                    scale: _ringExpand.value,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFD97706).withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Bell ──────────────────────────────────────────────────────
          Positioned(
            top: size.height * 0.11,
            left: 0,
            right: 0,
            child: ScaleTransition(
              scale: _bellBounce,
              child: AnimatedBuilder(
                animation: _bellSwing,
                builder: (ctx, child) =>
                    Transform.rotate(angle: _bellSwing.value, child: child),
                child: Center(child: _buildBell()),
              ),
            ),
          ),

          // ── Bottom content ─────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _contentSlide,
              child: FadeTransition(
                opacity: _contentFade,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(26, 0, 26, bottomPad + 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Stay in the loop',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'We\'ll remind you every 5 hours with\ntop games, new drops & trending picks.',
                        style: TextStyle(
                          color: Color(0xFF8888BB),
                          fontSize: 15,
                          height: 1.55,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // ── Enable button ──────────────────────────────────
                      ScaleTransition(
                        scale: _buttonScale,
                        child: GestureDetector(
                          onTap: _isLoading ? null : _onEnable,
                          child: AnimatedBuilder(
                            animation: _pulse,
                            builder: (ctx, child) => Transform.scale(
                              scale: _isLoading
                                  ? 1.0
                                  : _pulse.value * 0.97 + 0.03,
                              child: child,
                            ),
                            child: Container(
                              width: double.infinity,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6D28D9),
                                    Color(0xFF7C3AED),
                                    Color(0xFFA855F7),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF7C3AED,
                                    ).withOpacity(0.5),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.notifications_active_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Enable Notifications',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Skip ───────────────────────────────────────────
                      GestureDetector(
                        onTap: _goHome,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'Maybe later',
                            style: TextStyle(
                              color: Color(0xFF4444AA),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBell() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (ctx, child) =>
          Transform.scale(scale: _pulse.value, child: child),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD97706).withOpacity(0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Bell body
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.35, -0.35),
                colors: [
                  Color(0xFFFBBF24),
                  Color(0xFFD97706),
                  Color(0xFF92400E),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD97706).withOpacity(0.45),
                  blurRadius: 35,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: const Icon(
              Icons.notifications_rounded,
              color: Color(0xFFFEF3C7),
              size: 66,
            ),
          ),
          // Shiny highlight
          Positioned(
            top: 30,
            left: 54,
            child: Container(
              width: 18,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
