import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:x7ero_games/app/modules/home/GameModel.dart';

class GamePlayerView extends StatefulWidget {
  final GameModel game;
  const GamePlayerView({super.key, required this.game});

  @override
  State<GamePlayerView> createState() => _GamePlayerViewState();
}

class _GamePlayerViewState extends State<GamePlayerView> {
  late final WebViewController _webController;
  final RxBool _isLoading = true.obs;
  final RxInt _loadingProgress = 0.obs;
  final RxBool _isFullscreen = false.obs;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0D0D14))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            _isLoading.value = true;
            _loadingProgress.value = 0;
          },
          onProgress: (progress) {
            _loadingProgress.value = progress;
          },
          onPageFinished: (_) {
            _isLoading.value = false;
          },
          onWebResourceError: (error) {
            _isLoading.value = false;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.game.gameURL));
  }

  void _toggleFullscreen() {
    final entering = !_isFullscreen.value;
    _isFullscreen.value = entering;
    if (entering) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      // Lock to landscape if game is landscape-only
      if (widget.game.horizontal && !widget.game.vertical) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      }
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  @override
  void dispose() {
    // Restore UI and orientation when leaving
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: Colors.black,
        // Hide system bars in fullscreen
        body: _isFullscreen.value ? _buildFullscreenBody() : _buildNormalBody(),
      ),
    );
  }

  // ─── NORMAL MODE ──────────────────────────────────────────────────────────
  Widget _buildNormalBody() {
    return Column(
      children: [
        _buildTopBar(),
        _buildProgressBar(),
        Expanded(child: _buildWebView()),
        _buildBottomBar(),
      ],
    );
  }

  // ─── FULLSCREEN MODE ──────────────────────────────────────────────────────
  Widget _buildFullscreenBody() {
    return Stack(
      children: [
        Positioned.fill(child: _buildWebView()),
        // Floating exit button
        Positioned(
          top: 40,
          right: 16,
          child: GestureDetector(
            onTap: _toggleFullscreen,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.fullscreen_exit_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Exit',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Loading overlay in fullscreen
        Obx(() {
          if (!_isLoading.value) return const SizedBox.shrink();
          return _buildLoadingOverlay();
        }),
      ],
    );
  }

  // ─── TOP BAR ──────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      color: const Color(0xFF0D0D14),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      child: Row(
        children: [
          // Back
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: widget.game.thumbnail.isNotEmpty
                ? Image.network(
                    widget.game.thumbnail,
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 32,
                      height: 32,
                      color: const Color(0xFF1A1A2E),
                      child: const Icon(
                        Icons.videogame_asset_rounded,
                        color: Color(0xFF7C3AED),
                        size: 16,
                      ),
                    ),
                  )
                : Container(
                    width: 32,
                    height: 32,
                    color: const Color(0xFF1A1A2E),
                    child: const Icon(
                      Icons.videogame_asset_rounded,
                      color: Color(0xFF7C3AED),
                      size: 16,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.game.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Reload
          IconButton(
            onPressed: () {
              _webController.reload();
              _isLoading.value = true;
            },
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white70,
              size: 22,
            ),
          ),
          // Fullscreen
          IconButton(
            onPressed: _toggleFullscreen,
            icon: const Icon(
              Icons.fullscreen_rounded,
              color: Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  // ─── PROGRESS BAR ─────────────────────────────────────────────────────────
  Widget _buildProgressBar() {
    return Obx(() {
      if (!_isLoading.value) return const SizedBox(height: 2);
      return LinearProgressIndicator(
        value: _loadingProgress.value / 100,
        backgroundColor: const Color(0xFF1E1E2E),
        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
        minHeight: 2,
      );
    });
  }

  // ─── WEBVIEW ──────────────────────────────────────────────────────────────
  Widget _buildWebView() {
    return Stack(
      children: [
        WebViewWidget(controller: _webController),
        // Loading overlay (normal mode)
        Obx(() {
          if (!_isLoading.value) return const SizedBox.shrink();
          return _buildLoadingOverlay();
        }),
      ],
    );
  }

  // ─── LOADING OVERLAY ──────────────────────────────────────────────────────
  Widget _buildLoadingOverlay() {
    return Container(
      color: const Color(0xFF0D0D14),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Game thumbnail
            if (widget.game.thumbnail.isNotEmpty)
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    widget.game.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF1A1A2E),
                      child: const Icon(
                        Icons.videogame_asset_rounded,
                        color: Color(0xFF7C3AED),
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              widget.game.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Loading game...',
              style: TextStyle(color: Color(0xFF8888AA), fontSize: 13),
            ),
            const SizedBox(height: 28),
            Obx(
              () => SizedBox(
                width: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _loadingProgress.value > 0
                        ? _loadingProgress.value / 100
                        : null,
                    backgroundColor: const Color(0xFF1E1E2E),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF7C3AED),
                    ),
                    minHeight: 4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(
              () => Text(
                _loadingProgress.value > 0 ? '${_loadingProgress.value}%' : '',
                style: const TextStyle(color: Color(0xFF7C3AED), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── BOTTOM BAR ───────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      height: 52 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D14),
        border: Border(top: BorderSide(color: Color(0xFF1E1E2E))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _bottomAction(
            icon: Icons.arrow_back_ios_new_rounded,
            label: 'Back',
            onTap: () => _webController.goBack(),
          ),
          _bottomAction(
            icon: Icons.arrow_forward_ios_rounded,
            label: 'Forward',
            onTap: () => _webController.goForward(),
          ),
          _bottomAction(
            icon: Icons.refresh_rounded,
            label: 'Restart',
            onTap: () {
              _webController.reload();
              _isLoading.value = true;
            },
          ),
          _bottomAction(
            icon: Icons.fullscreen_rounded,
            label: 'Fullscreen',
            onTap: _toggleFullscreen,
          ),
          _bottomAction(
            icon: Icons.close_rounded,
            label: 'Exit',
            onTap: () => Get.back(),
            isRed: true,
          ),
        ],
      ),
    );
  }

  Widget _bottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isRed = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isRed ? const Color(0xFFEF4444) : Colors.white70,
            size: 20,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: isRed ? const Color(0xFFEF4444) : const Color(0xFF8888AA),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
