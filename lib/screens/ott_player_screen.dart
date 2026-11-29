import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../models/video_item.dart';
import '../providers/player_provider.dart';
import '../services/shorts_service.dart';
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

  /// Launch 100% Native VideoPlayerScreen (ExoPlayer) with Direct HLS / MP4 Stream
  /// Zero WebViews, Zero Error 152, Zero Third-Party UI
  static void playMedia(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? youtubeId,
    String? streamUrl,
    String category = 'Entertainment',
    String quality = '1080p HD',
    int durationMs = 0,
  }) async {
    // 1. Pause background music player
    try {
      Provider.of<PlayerProvider>(context, listen: false).pause();
    } catch (_) {}

    String finalStreamUrl = streamUrl ?? '';
    String? companionAudioUrl;
    String? fallbackUrl;
    String resolvedQuality = quality;

    // 2. If streamUrl is empty or not direct, resolve highest-resolution 1080p/720p stream
    if (finalStreamUrl.isEmpty || (!finalStreamUrl.contains('.m3u8') && !finalStreamUrl.contains('.mp4'))) {
      if (youtubeId != null && youtubeId.isNotEmpty) {
        bool dialogShown = false;
        if (context.mounted) {
          dialogShown = true;
          showDialog(
            context: context,
            useRootNavigator: true,
            barrierDismissible: false,
            builder: (_) => const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
            ),
          );
        }
        try {
          final hdInfo = await ShortsService().resolveBestHdStream(youtubeId, category);
          finalStreamUrl = hdInfo['videoUrl'] ?? '';
          final aud = hdInfo['audioUrl'] ?? '';
          if (aud.isNotEmpty) companionAudioUrl = aud;
          final fb = hdInfo['fallbackUrl'] ?? '';
          if (fb.isNotEmpty) fallbackUrl = fb;
          if ((hdInfo['resolution'] ?? '').isNotEmpty) {
            resolvedQuality = hdInfo['resolution']!;
          }
        } finally {
          if (dialogShown && context.mounted) {
            try {
              Navigator.of(context, rootNavigator: true).pop();
            } catch (_) {}
          }
        }
      }
    }

    if (finalStreamUrl.isEmpty) {
      finalStreamUrl = ShortsService().getFallbackStreamUrl(category, youtubeId);
    }

    if (!context.mounted) return;

    // 3. Launch Native VideoPlayerScreen (ExoPlayer with Full Screen Fit, Gesture Controls, 1080p, Subtitles)
    final video = VideoItem(
      id: 'ott_${title.hashCode.abs()}',
      title: title,
      displayName: title,
      path: finalStreamUrl,
      duration: durationMs,
      size: 0,
      resolution: resolvedQuality,
      folder: category,
      companionAudioUrl: companionAudioUrl,
      fallbackPath: fallbackUrl,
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
    #logo, a#logo, .ytm-logo, ytm-home-logo, .topbar-logo, yt-icon.topbar-logo,
    #header-bar, .mobile-topbar-header, ytm-header-bar, .topbar-header,
    .pivot-bar, ytm-pivot-bar-renderer,
    .watch-below-the-player, ytm-item-section-renderer,
    ytm-related-chip-cloud-renderer,
    ytm-companion-ad-renderer,
    ytm-promoted-sparkles-web-renderer,
    .ytm-open-app-button, ytm-mealbar-promo-renderer, .mealbar, .upsell-dialog,
    ytm-engagement-panel-section-list-renderer,
    ytm-comment-section-renderer, .engagement-panel,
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
      -webkit-user-select: none !important;
    }
    #player-container-id, .player-container, .player-size {
      width: 100vw !important;
      height: 100vh !important;
      position: fixed !important;
      top: 0 !important;
      left: 0 !important;
      z-index: 100 !important;
      background: #000000 !important;
    }
    video {
      width: 100vw !important;
      height: 100vh !important;
      object-fit: contain !important;
      background: #000000 !important;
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
            if (url.contains('youtube.com') ||
                url.contains('googlevideo.com') ||
                url.contains('google.com') ||
                url.contains('gstatic.com') ||
                url.contains('accounts.google.com') ||
                url.startsWith('http://') ||
                url.startsWith('https://')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
            _injectAutoPlayAndStyling();
          },
          onProgress: (progress) {
            if (progress > 20) {
              _injectAutoPlayAndStyling();
            }
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
            _injectAutoPlayAndStyling();
          },
          onWebResourceError: (error) {
            debugPrint('OttPlayer WebResourceError: ${error.description}');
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
      // Primary Engine: Direct mobile watch URL (immune to embed restriction / Error 150)
      final watchUrl = 'https://m.youtube.com/watch?v=$_activeVideoId';
      _controller.loadRequest(
        Uri.parse(watchUrl),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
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
    ''').catchError((_) {});

    // 2. Continuous smart auto-play loop (polls until video is playing)
    _controller.runJavaScript('''
      (function() {
        if (window._msixaPlayLoopActive) return;
        window._msixaPlayLoopActive = true;

        function triggerPlay() {
          try {
            var v = document.querySelector('video');
            if (v) {
              if (v.paused) {
                v.muted = false;
                v.play().catch(function() {
                  v.muted = true;
                  v.play().then(function() {
                    setTimeout(function() { v.muted = false; }, 400);
                  }).catch(function(){});
                });
              }
            }
            var btn = document.querySelector('.ytp-large-play-button') ||
                      document.querySelector('button.ytp-play-button') ||
                      document.querySelector('.player-placeholder') ||
                      document.querySelector('#player-control-overlay');
            if (btn) btn.click();
          } catch(e) {}
        }

        triggerPlay();
        var count = 0;
        var intervalId = setInterval(function() {
          count++;
          var v = document.querySelector('video');
          if (v && !v.paused && v.currentTime > 0) {
            clearInterval(intervalId);
          } else {
            triggerPlay();
          }
          if (count > 20) clearInterval(intervalId);
        }, 500);
      })();
    ''').catchError((_) {});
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
    try {
      _controller.runJavaScript('''
        (function() {
          var v = document.querySelector('video');
          if (v) { v.pause(); v.muted = true; }
        })();
      ''');
    } catch (_) {}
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
