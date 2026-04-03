import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

// ── Notification Service ─────────────────────────────────────────────────────
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _scheduledKey = 'notifications_scheduled';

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

  Future<bool> requestAndSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyScheduled = prefs.getBool(_scheduledKey) ?? false;
    if (alreadyScheduled) return true;

    if (GetPlatform.isAndroid) {
      final status = await Permission.notification.request();
      if (status.isDenied || status.isPermanentlyDenied) return false;
    }

    if (GetPlatform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      if (granted != true) return false;
    }

    await _scheduleEvery5Hours();
    await prefs.setBool(_scheduledKey, true);
    return true;
  }

  Future<void> _scheduleEvery5Hours() async {
    await _plugin.cancelAll();

    final installTime = DateTime.now();
    final rng = Random();
    const int total = 20;

    for (int i = 1; i <= total; i++) {
      final scheduledAt = installTime.add(Duration(hours: 5 * i));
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
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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
  late AnimationController _iconController;
  late AnimationController _contentController;
  late AnimationController _buttonController;
  late AnimationController _pulseController;
  late AnimationController _ringController;

  late Animation<double> _iconBounce;
  late Animation<double> _iconSwing;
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

    _iconController = AnimationController(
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
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _iconBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.elasticOut),
    );

    _iconSwing = Tween<double>(begin: -0.06, end: 0.06).animate(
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

    _pulse = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _ringExpand = Tween<double>(
      begin: 0.4,
      end: 1.6,
    ).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));
    _ringFade = Tween<double>(
      begin: 0.5,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));

    _iconController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _contentController.forward();
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _buttonController.forward();
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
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
    try {
      await svc.requestAndSchedule();
    } catch (e) {
      debugPrint('Notification error: $e');
    }
    _goHome();
  }

  void _goHome() => Get.offAllNamed('/home');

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
                  center: const Alignment(0, -0.5),
                  radius: 1.0,
                  colors: [
                    const Color(0xFF3B1A6E).withOpacity(0.6),
                    const Color(0xFF07060F),
                  ],
                ),
              ),
            ),
          ),

          // ── Pulse ring 1 ───────────────────────────────────────────────
          Positioned(
            top: size.height * 0.09,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _ringController,
              builder: (ctx, _) => Center(
                child: Opacity(
                  opacity: _ringFade.value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: _ringExpand.value,
                    child: Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF7C3AED).withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Pulse ring 2 (offset by half cycle) ───────────────────────
          Positioned(
            top: size.height * 0.09,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _ringController,
              builder: (ctx, _) {
                final t = (_ringController.value + 0.5) % 1.0;
                final expand = 0.4 + t * 1.2;
                final fade = (1.0 - t) * 0.4;
                return Center(
                  child: Opacity(
                    opacity: fade.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: expand,
                      child: Container(
                        width: 230,
                        height: 230,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFA855F7).withOpacity(0.35),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── 3D PNG icon (bounces in + gentle swing + pulse) ────────────
          Positioned(
            top: size.height * 0.09,
            left: 0,
            right: 0,
            child: ScaleTransition(
              scale: _iconBounce,
              child: AnimatedBuilder(
                animation: _iconSwing,
                builder: (ctx, child) =>
                    Transform.rotate(angle: _iconSwing.value, child: child),
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (ctx, child) =>
                      Transform.scale(scale: _pulse.value, child: child),
                  child: Center(
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: Image.asset(
                        'assets/notification_icon.png',
                        // ──────────────────────────────────────────────────
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.notifications_rounded,
                          color: Color(0xFFFBBF24),
                          size: 200,
                        ),
                      ),
                    ),
                  ),
                ),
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
                      // Headline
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
                      const SizedBox(height: 24),

                      // Pills
                      const SizedBox(height: 32),

                      // Enable button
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

                      // Skip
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
}
