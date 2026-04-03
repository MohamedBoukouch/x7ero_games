import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'splash_notification_screen.dart';

class SplashWelcomeScreen extends StatefulWidget {
  const SplashWelcomeScreen({super.key});

  @override
  State<SplashWelcomeScreen> createState() => _SplashWelcomeScreenState();
}

class _SplashWelcomeScreenState extends State<SplashWelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _gridController;
  late AnimationController _textController;
  late AnimationController _buttonController;
  late AnimationController _shimmerController;

  late Animation<double> _gridFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _textFade;
  late Animation<double> _buttonScale;
  late Animation<double> _buttonFade;

  // 12 random thumbnail URLs picked from games.json → images[0]
  List<String> _thumbnails = [];
  bool _jsonLoaded = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadRandomThumbnails();
  }

  // ── Animations ─────────────────────────────────────────────────────────────
  void _setupAnimations() {
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _gridFade = CurvedAnimation(parent: _gridController, curve: Curves.easeOut);
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
        );
    _textFade = CurvedAnimation(parent: _textController, curve: Curves.easeOut);
    _buttonScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.elasticOut),
    );
    _buttonFade = CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeOut,
    );
  }

  void _startAnimations() {
    _gridController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _textController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _buttonController.forward();
    });
  }

  // ── Load 12 RANDOM images from games.json ──────────────────────────────────
  // Structure: data['segments'][0]['hits'][i]['images'][0]
  Future<void> _loadRandomThumbnails() async {
    try {
      final String raw = await rootBundle.loadString('assets/games.json');
      final Map<String, dynamic> data = json.decode(raw);

      final hits = (data['segments'] as List)[0]['hits'] as List;

      // Collect all games that have at least one image
      final allUrls = <String>[];
      for (final hit in hits) {
        final images = hit['images'];
        if (images is List && images.isNotEmpty) {
          final url = images[0];
          if (url is String && url.isNotEmpty) {
            allUrls.add(url);
          }
        }
      }

      // Shuffle and take 12 random ones
      allUrls.shuffle(Random());
      final picked = allUrls.take(12).toList();

      if (mounted) {
        setState(() {
          _thumbnails = picked;
          _jsonLoaded = true;
        });
        _startAnimations();
      }
    } catch (_) {
      // Fallback — empty placeholders so screen still shows
      if (mounted) {
        setState(() {
          _thumbnails = List.filled(12, '');
          _jsonLoaded = true;
        });
        _startAnimations();
      }
    }
  }

  @override
  void dispose() {
    _gridController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0818),
      body: Stack(
        children: [
          // ── Background radial glow ─────────────────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 1.2,
                  colors: [
                    const Color(0xFF3B1A6E),
                    const Color(0xFF1A0A3E),
                    const Color(0xFF0D0818),
                  ],
                ),
              ),
            ),
          ),

          // ── Game grid — top 62% ────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.62,
            child: Stack(
              children: [
                // Grid content
                _jsonLoaded
                    ? FadeTransition(opacity: _gridFade, child: _buildGrid())
                    : _buildShimmerGrid(),

                // Bottom fade overlay (grid → background)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 160,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF0D0818).withOpacity(0.75),
                          const Color(0xFF0D0818),
                        ],
                      ),
                    ),
                  ),
                ),

                // Logo badge top-center
                Positioned(
                  top: topPad + 16,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildLogoBadge()),
                ),
              ],
            ),
          ),

          // ── Bottom: headline + button ──────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: bottomPad + 32,
                left: 28,
                right: 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Headline
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          const Text(
                            'Welcome to',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              letterSpacing: -0.5,
                            ),
                          ),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                Color(0xFFA855F7),
                                Color(0xFFEC4899),
                                Color(0xFF7C3AED),
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'X7ero Games',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                                letterSpacing: -1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Jump into 2,500+ games instantly',
                            style: TextStyle(
                              color: Color(0xFF9999CC),
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Continue button with shimmer sweep
                  ScaleTransition(
                    scale: _buttonScale,
                    child: FadeTransition(
                      opacity: _buttonFade,
                      child: GestureDetector(
                        onTap: () => Get.off(
                          () => const SplashNotificationScreen(),
                          transition: Transition.fadeIn,
                          duration: const Duration(milliseconds: 400),
                        ),
                        child: AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (_, child) => Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: LinearGradient(
                                begin: Alignment(
                                  -1 + _shimmerController.value * 2,
                                  0,
                                ),
                                end: Alignment(_shimmerController.value * 2, 0),
                                colors: const [
                                  Color(0xFF6D28D9),
                                  Color(0xFF7C3AED),
                                  Color(0xFFA855F7),
                                  Color(0xFF7C3AED),
                                  Color(0xFF6D28D9),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF7C3AED,
                                  ).withOpacity(0.5),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: child,
                          ),
                          child: const Center(
                            child: Text(
                              'Continue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Real game grid ─────────────────────────────────────────────────────────
  Widget _buildGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemCount: _thumbnails.length,
      itemBuilder: (ctx, i) {
        final url = _thumbnails[i];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 480 + (i * 55)),
          curve: Curves.easeOutBack,
          builder: (_, val, child) => Transform.scale(scale: val, child: child),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: url.isNotEmpty
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) =>
                        progress == null ? child : const _ShimmerBox(),
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
                : _placeholder(),
          ),
        );
      },
    );
  }

  // ── Shimmer skeleton while JSON loads ─────────────────────────────────────
  Widget _buildShimmerGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemCount: 12,
      itemBuilder: (_, __) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: const _ShimmerBox(),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFF1A0A3E),
    child: const Icon(
      Icons.videogame_asset_rounded,
      color: Color(0xFF7C3AED),
      size: 32,
    ),
  );

  // ── Logo badge ─────────────────────────────────────────────────────────────
  Widget _buildLogoBadge() {
    return Container();
  }
}

// ── Shimmer animation box ──────────────────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox();

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _anim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                const Color(0xFF1A0A3E),
                const Color(0xFF2D1A5E),
                _anim.value,
              )!,
              Color.lerp(
                const Color(0xFF2D1A5E),
                const Color(0xFF1A0A3E),
                _anim.value,
              )!,
            ],
          ),
        ),
      ),
    );
  }
}
