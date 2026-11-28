import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/video_item.dart';
import '../providers/player_provider.dart';
import 'video_player_screen.dart';

/// In-App OTT Video Player supporting YouTube embeds, Web Series, and direct HLS/MP4 streams.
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

  /// Helper launcher: if it's a direct .m3u8 or .mp4 stream, route to VideoPlayerScreen;
  /// otherwise launch in-app OttPlayerScreen with YouTube embed engine.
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
    // 1. Pause music player so video sound plays with 100% clarity
    try {
      Provider.of<PlayerProvider>(context, listen: false).pause();
    } catch (_) {}

    // 2. Direct HLS or MP4 streams go to native VideoPlayerScreen (ExoPlayer)
    final url = streamUrl ?? '';
    final isDirectStream = url.startsWith('http') &&
        (url.contains('.m3u8') || url.contains('.mp4') || !url.contains('youtu'));

    if (isDirectStream && (youtubeId == null || youtubeId.isEmpty)) {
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

    // 3. YouTube OTT show, movie, or series episode -> OttPlayerScreen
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
  bool _hasError = false;
  bool _showTopOverlay = true;

  @override
  void initState() {
    super.initState();

    // 1. Pause music player
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<PlayerProvider>(context, listen: false).pause();
      } catch (_) {}
    });

    // 2. Immersive System UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // 3. Initialize WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            // Only trigger fatal error if main frame fails (ignore harmless tracker / ad / subresource drops)
            if (error.isForMainFrame == true) {
              if (mounted) setState(() => _hasError = true);
            }
          },
        ),
      );

    _loadVideoContent();
  }

  void _loadVideoContent() {
    final ytId = widget.youtubeId ?? _extractYouTubeId(widget.streamUrl ?? '');
    if (ytId.isNotEmpty) {
      final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body {
      width: 100%;
      height: 100%;
      background-color: #000000;
      overflow: hidden;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    iframe {
      width: 100vw;
      height: 100vh;
      border: 0;
    }
  </style>
</head>
<body>
  <iframe
    src="https://www.youtube.com/embed/$ytId?autoplay=1&controls=1&modestbranding=1&rel=0&playsinline=1&enablejsapi=1&iv_load_policy=3&fs=1"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; fullscreen"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
      _controller.loadHtmlString(html, baseUrl: 'https://www.youtube.com');
    } else if (widget.streamUrl != null && widget.streamUrl!.isNotEmpty) {
      _controller.loadRequest(Uri.parse(widget.streamUrl!));
    }
  }

  String _extractYouTubeId(String url) {
    if (url.isEmpty) return '';
    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    return match?.group(1) ?? '';
  }

  @override
  void dispose() {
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
      body: Stack(
        children: [
          // 1. YouTube Embedded Video Surface
          GestureDetector(
            onTap: () {
              setState(() => _showTopOverlay = !_showTopOverlay);
            },
            child: SizedBox.expand(
              child: WebViewWidget(controller: _controller),
            ),
          ),

          // 2. Loading Spinner
          if (_isLoading)
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFFE50914)),
                    const SizedBox(height: 16),
                    Text(
                      'Loading ${widget.title}...',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),

          // 3. Error Fallback
          if (_hasError)
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load video stream',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Please check your internet connection',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50914),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                      label: const Text('Retry', style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        setState(() {
                          _hasError = false;
                          _isLoading = true;
                        });
                        _loadVideoContent();
                      },
                    ),
                  ],
                ),
              ),
            ),

          // 4. Sleek Top Navigation Overlay (Auto-fade / toggle on tap)
          AnimatedOpacity(
            opacity: _showTopOverlay ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: !_showTopOverlay,
              child: Container(
                padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xEE000000),
                      Color(0x99000000),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 0.8),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                            Text(
                              widget.subtitle!,
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE50914),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.quality,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
