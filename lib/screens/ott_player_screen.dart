import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../models/video_item.dart';
import '../providers/player_provider.dart';
import 'video_player_screen.dart';

/// In-App OTT Video Player supporting verified streams, movies, and series
/// With dual-layer fallback:
/// Layer 1: Privacy-enhanced direct embed (youtube-nocookie)
/// Layer 2: Seamless mobile watch engine (m.youtube.com) with clutter-free cinema overlay
class OttPlayerScreen extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? youtubeId;
  final String? streamUrl;
  final String category;
  final String quality;

  const OttPlayerScreen({
    Key? key,
    required this.title,
    this.subtitle,
    this.youtubeId,
    this.streamUrl,
    this.category = 'Entertainment',
    this.quality = '1080p HD',
  }) : super(key: key);

  /// Helper launcher: if it's a direct .m3u8 or .mp4 stream, route to native VideoPlayerScreen (ExoPlayer);
  /// otherwise launch in-app OttPlayerScreen.
  static void playMedia(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? youtubeId,
    String? streamUrl,
    String category = 'Entertainment',
    String quality = '1080p HD',
    int durationMs = 0,
  }) {
    // 1. Pause music player
    try {
      Provider.of<PlayerProvider>(context, listen: false).pause();
    } catch (_) {}

    // 2. Direct HLS (.m3u8) streams go to native VideoPlayerScreen (ExoPlayer)
    final url = streamUrl ?? '';
    final isDirectM3u8 = url.startsWith('http') && url.contains('.m3u8');

    if (isDirectM3u8 && (youtubeId == null || youtubeId.isEmpty)) {
      final video = VideoItem(
        id: 'ott_${title.hashCode.abs()}',
        title: title,
        displayName: title,
        path: url,
        duration: durationMs,
        size: 0,
        resolution: quality,
        folder: category,
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(
            video: video,
            playlist: [video],
          ),
        ),
      );
      return;
    }

    // 3. YouTube ID or stream URL -> in-app OttPlayerScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OttPlayerScreen(
          title: title,
          subtitle: subtitle,
          youtubeId: youtubeId,
          streamUrl: streamUrl,
          category: category,
          quality: quality,
        ),
      ),
    );
  }

  @override
  State<OttPlayerScreen> createState() => _OttPlayerScreenState();
}

class _OttPlayerScreenState extends State<OttPlayerScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _showTopOverlay = true;
  Timer? _overlayTimer;
  String _activeVideoId = '';
  bool _triedFallback = false;

  static const String _cinemaCleanupCss = '''
    #header-bar, .mobile-topbar-header, ytm-header-bar,
    .pivot-bar, ytm-pivot-bar-renderer,
    .watch-below-the-player, ytm-item-section-renderer,
    ytm-related-chip-cloud-renderer,
    ytm-companion-ad-renderer,
    ytm-promoted-sparkles-web-renderer,
    .ytm-open-app-button, ytm-mealbar-promo-renderer,
    ytm-engagement-panel-section-list-renderer,
    ytm-comment-section-renderer,
    .standalone-collection-badge-renderer,
    .yt-spec-button-shape-next--mono {
      display: none !important;
      visibility: hidden !important;
      height: 0px !important;
      width: 0px !important;
      pointer-events: none !important;
    }
    html, body {
      background-color: #000000 !important;
      margin: 0 !important;
      padding: 0 !important;
      overflow: hidden !important;
      user-select: none !important;
    }
    #player-container-id, .player-container {
      width: 100vw !important;
      height: 100vh !important;
      position: fixed !important;
      top: 0 !important;
      left: 0 !important;
      z-index: 9999 !important;
      background: #000 !important;
    }
    video {
      width: 100vw !important;
      height: 100vh !important;
      object-fit: contain !important;
      background: #000 !important;
    }
  ''';

  @override
  void initState() {
    super.initState();

    // Pause music player
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<PlayerProvider>(context, listen: false).pause();
      } catch (_) {}
    });

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _activeVideoId = widget.youtubeId ?? _extractVideoId(widget.streamUrl ?? '');

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;
            // Prevent launching external YouTube or Play Store app
            if (url.startsWith('intent://') ||
                url.startsWith('market://') ||
                url.startsWith('vnd.youtube:') ||
                url.startsWith('youtube://')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _isLoading = false);
            _injectAutoPlayAndStyling();
          },
          onWebResourceError: (error) {
            debugPrint('OttPlayer WebResourceError: ${error.description}');
            // Auto-fallback to mobile watch if embed gives error
            if (!_triedFallback && _activeVideoId.isNotEmpty) {
              _triggerMobileWatchFallback();
            }
          },
        ),
      );

    // CRITICAL for Android: Allow auto-playback without requiring physical user tap gesture
    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(false);
      (_controller.platform as AndroidWebViewController).setMediaPlaybackRequiresUserGesture(false);
    }

    _startVideoPlayback();
    _startOverlayHideTimer();
  }

  void _startVideoPlayback() {
    if (_activeVideoId.isNotEmpty) {
      // Layer 1: Privacy-enhanced direct embed (youtube-nocookie)
      final embedUrl =
          'https://www.youtube-nocookie.com/embed/$_activeVideoId?autoplay=1&playsinline=1&enablejsapi=1&rel=0&modestbranding=1&fs=1&controls=1';
      _controller.loadRequest(
        Uri.parse(embedUrl),
        headers: const {
          'Referer': 'https://www.youtube.com',
        },
      );
    } else if (widget.streamUrl != null && widget.streamUrl!.isNotEmpty) {
      _controller.loadRequest(Uri.parse(widget.streamUrl!));
    }
  }

  void _triggerMobileWatchFallback() {
    _triedFallback = true;
    final watchUrl = 'https://m.youtube.com/watch?v=$_activeVideoId';
    _controller.loadRequest(
      Uri.parse(watchUrl),
      headers: const {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      },
    );
  }

  void _injectAutoPlayAndStyling() {
    // 1. Inject cleanup CSS
    _controller.runJavaScript('''
      (function() {
        var style = document.getElementById('msixa_cinema_css');
        if (!style) {
          style = document.createElement('style');
          style.id = 'msixa_cinema_css';
          style.type = 'text/css';
          style.innerText = `$_cinemaCleanupCss`;
          document.head.appendChild(style);
        }
      })();
    ''');

    // 2. Auto-play video and unmute
    _controller.runJavaScript('''
      (function() {
        try {
          var vid = document.querySelector('video');
          if (vid) {
            vid.muted = false;
            vid.play().catch(function(){});
          }
          var playBtn = document.querySelector('.ytp-large-play-button') || document.querySelector('.ytp-play-button');
          if (playBtn) playBtn.click();
        } catch(e) {}
      })();
    ''');

    // 3. Check for Error 150 (embed disabled) and fallback
    _controller.runJavaScript('''
      (function() {
        var err = document.querySelector('.ytp-error') || document.querySelector('.ytp-error-content');
        if (err && window.location.href.indexOf('/watch') === -1) {
          window.location.href = 'https://m.youtube.com/watch?v=$_activeVideoId';
        }
      })();
    ''');
  }

  String _extractVideoId(String url) {
    if (url.isEmpty) return '';
    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    return match?.group(1) ?? '';
  }

  void _startOverlayHideTimer() {
    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showTopOverlay = false);
    });
  }

  void _toggleOverlay() {
    setState(() {
      _showTopOverlay = !_showTopOverlay;
    });
    if (_showTopOverlay) {
      _startOverlayHideTimer();
    }
  }

  @override
  void dispose() {
    _overlayTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleOverlay,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Direct Web Video Player (Full Screen)
            WebViewWidget(controller: _controller),

            // 2. Loading Indicator Overlay
            if (_isLoading)
              Container(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF101726),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.5)),
                        ),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.title,
                        style: GoogleFonts.syne(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Connecting to MSIXA Cinema Stream...',
                        style: TextStyle(color: Color(0xFF00E5FF), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),

            // 3. Top Header Bar (Animated Overlay)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              top: _showTopOverlay ? 0 : -90,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 6,
                  left: 12,
                  right: 16,
                  bottom: 16,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.85),
                      Colors.black.withOpacity(0.4),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    // Back Button
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),

                    // Title & Subtitle Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: GoogleFonts.syne(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle!,
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Quality Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF00E5FF), width: 0.8),
                      ),
                      child: Text(
                        widget.quality,
                        style: const TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
