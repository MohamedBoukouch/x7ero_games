import 'package:flutter/material.dart';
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

  // Game thumbnails from your real app — replace URLs with your assets if needed
  final List<String> _gameThumbnails = [
    'https://imgs.crazygames.com/bloxd-io_16x9/20250320050437/bloxd-io_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/screw-bolt-and-nuts_16x9/20250311033906/screw-bolt-and-nuts_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/extreme-drifters_16x9/20241017081022/extreme-drifters_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/chess_16x9/20250312062815/chess_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/designville-merge-and-design_16x9/20250311043633/designville-merge-and-design_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/solitaire-frvr_16x9/20250311043633/solitaire-frvr_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/piece-of-cake-cooking-game_16x9/20250312062815/piece-of-cake-cooking-game_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/count-masters-crowd-clash_16x9/20250312062815/count-masters-crowd-clash_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/rocket-goal_16x9/20250314062815/rocket-goal_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/iron-snout_16x9/20250311043633/iron-snout_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/8-ball-billiards-classic_16x9/20250312062815/8-ball-billiards-classic_16x9-cover?metadata=none&quality=40&width=264',
    'https://imgs.crazygames.com/karting-rush_16x9/20250311043633/karting-rush_16x9-cover?metadata=none&quality=40&width=264',
  ];

  @override
  void initState() {
    super.initState();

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

    // Staggered entry
    _gridController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _textController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _buttonController.forward();
    });
  }

  @override
  void dispose() {
    _gridController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0818),
      body: Stack(
        children: [
          // ── Deep purple radial glow background ─────────────────────────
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

          // ── Animated game grid (top ~60% of screen) ────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.62,
            child: FadeTransition(
              opacity: _gridFade,
              child: Stack(
                children: [
                  _buildGameGrid(),
                  // Gradient overlay at bottom of grid (fade into content)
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
                            const Color(0xFF0D0818).withOpacity(0.7),
                            const Color(0xFF0D0818),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Logo badge centered top
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 0,
                    right: 0,
                    child: Center(child: _buildLogoBadge()),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom content: text + button ──────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 32,
                left: 28,
                right: 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Main headline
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

                  // Continue button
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
                          builder: (context, child) {
                            return Container(
                              width: double.infinity,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                gradient: LinearGradient(
                                  begin: Alignment(
                                    -1 + _shimmerController.value * 2,
                                    0,
                                  ),
                                  end: Alignment(
                                    _shimmerController.value * 2,
                                    0,
                                  ),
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
                            );
                          },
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

  Widget _buildGameGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemCount: _gameThumbnails.length,
      itemBuilder: (ctx, i) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 500 + (i * 60)),
          curve: Curves.easeOutBack,
          builder: (ctx, val, child) =>
              Transform.scale(scale: val, child: child),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              _gameThumbnails[i],
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1A0A3E),
                child: const Icon(
                  Icons.videogame_asset_rounded,
                  color: Color(0xFF7C3AED),
                  size: 32,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.3),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.videogame_asset_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'x7ero games',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
