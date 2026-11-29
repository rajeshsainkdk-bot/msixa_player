import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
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
  final bool isLive;

  const OttPlayerScreen({
    Key? key,
    required this.title,
    this.subtitle,
    this.youtubeId,
    this.streamUrl,
    this.category = 'Entertainment',
    this.quality = '1080p HD',
    this.isLive = false,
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
    bool isLive = false,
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

    final bool computedIsLive = isLive ||
        category.toLowerCase().contains('live') ||
        (finalStreamUrl.contains('.m3u8') && !finalStreamUrl.contains('mux.dev') && durationMs == 0);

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
      isLive: computedIsLive,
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

  @override
  void initState() {
    super.initState();

    // Pause background music & immediately delegate to Native VideoPlayerScreen (ExoPlayer)
    // 100% Native Playback, Zero WebViews, Zero Error 152-4, Zero Third-Party UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<PlayerProvider>(context, listen: false).pause();
      } catch (_) {}

      if (mounted) {
        Navigator.pop(context);
        OttPlayerScreen.playMedia(
          context,
          title: widget.title,
          subtitle: widget.subtitle,
          youtubeId: widget.youtubeId,
          streamUrl: widget.streamUrl,
          category: widget.category,
          quality: widget.quality,
          isLive: widget.isLive,
        );
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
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
    );
  }
}
