import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../providers/player_provider.dart';
import '../services/language_service.dart';
import '../services/open_ott_resolver_service.dart';

/// ReelShort / DramaBox Full-Screen Vertical Short Drama Player
/// Features:
/// - Swipe UP to next episode (Ep 1 -> Ep 2 -> Ep 3)
/// - Tap to Pause/Play
/// - Interactive Episodes Drawer Sheet
/// - Like, Share, and Auto-Next triggers
class ShortDramaPlayerScreen extends StatefulWidget {
  final ShortDramaSeries series;
  final int initialEpisodeIndex;

  const ShortDramaPlayerScreen({
    Key? key,
    required this.series,
    this.initialEpisodeIndex = 0,
  }) : super(key: key);

  @override
  State<ShortDramaPlayerScreen> createState() => _ShortDramaPlayerScreenState();
}

class _ShortDramaPlayerScreenState extends State<ShortDramaPlayerScreen> {
  late final PageController _pageController;
  late int _currentEpIndex;
  final Set<int> _likedEpisodes = {};

  @override
  void initState() {
    super.initState();
    _currentEpIndex = widget.initialEpisodeIndex.clamp(0, widget.series.episodes.length - 1);
    _pageController = PageController(initialPage: _currentEpIndex);

    // Pause background audio
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<PlayerProvider>(context, listen: false).pause();
      } catch (_) {}
    });

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _openEpisodesGrid() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _buildEpisodesDrawer(),
    );
  }

  Widget _buildEpisodesDrawer() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.70,
      decoration: const BoxDecoration(
        color: Color(0xFF101726),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Episodes (${widget.series.episodes.length})',
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                widget.series.genre,
                style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1.1,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: widget.series.episodes.length,
              itemBuilder: (context, idx) {
                final isCurrent = idx == _currentEpIndex;
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _pageController.animateToPage(
                      idx,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrent ? const Color(0xFFE50914) : Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isCurrent ? Colors.white : Colors.white12,
                        width: isCurrent ? 1.5 : 0.8,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${idx + 1}',
                        style: TextStyle(
                          color: isCurrent ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: widget.series.episodes.length,
        onPageChanged: (idx) {
          setState(() => _currentEpIndex = idx);
        },
        itemBuilder: (context, idx) {
          final ep = widget.series.episodes[idx];
          return _VerticalEpisodeItem(
            series: widget.series,
            episode: ep,
            isCurrentPage: idx == _currentEpIndex,
            isLiked: _likedEpisodes.contains(idx),
            onToggleLike: () {
              setState(() {
                if (_likedEpisodes.contains(idx)) {
                  _likedEpisodes.remove(idx);
                } else {
                  _likedEpisodes.add(idx);
                }
              });
            },
            onOpenEpisodesDrawer: _openEpisodesGrid,
            onNextEpisode: () {
              if (idx < widget.series.episodes.length - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _VerticalEpisodeItem extends StatefulWidget {
  final ShortDramaSeries series;
  final ShortDramaEpisode episode;
  final bool isCurrentPage;
  final bool isLiked;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenEpisodesDrawer;
  final VoidCallback onNextEpisode;

  const _VerticalEpisodeItem({
    Key? key,
    required this.series,
    required this.episode,
    required this.isCurrentPage,
    required this.isLiked,
    required this.onToggleLike,
    required this.onOpenEpisodesDrawer,
    required this.onNextEpisode,
  }) : super(key: key);

  @override
  State<_VerticalEpisodeItem> createState() => _VerticalEpisodeItemState();
}

class _VerticalEpisodeItemState extends State<_VerticalEpisodeItem> {
  late final WebViewController _webController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _webController = WebViewController()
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
        ),
      );

    _loadEpisodeVideo();
  }

  void _loadEpisodeVideo() {
    final ytId = widget.episode.youtubeId ?? '7DEPWW5cnTg';
    final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body {
      width: 100vw;
      height: 100vh;
      background: #000;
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
    src="https://www.youtube.com/embed/$ytId?autoplay=1&controls=1&modestbranding=1&rel=0&playsinline=1&iv_load_policy=3&fs=1"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; fullscreen"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
    _webController.loadHtmlString(html, baseUrl: 'https://www.youtube.com');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Full Vertical Video Frame
        SizedBox.expand(
          child: WebViewWidget(controller: _webController),
        ),

        // 2. Loading State
        if (_isLoading)
          Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFE50914)),
                  const SizedBox(height: 14),
                  Text(
                    'Loading Ep ${widget.episode.episodeNumber}...',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

        // 3. Top Header Bar (Back button, Drama title, Quality)
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 12,
          right: 12,
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.series.title,
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Ep ${widget.episode.episodeNumber} of ${widget.series.episodes.length} • ${widget.series.genre}',
                      style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: widget.series.isFullStory ? const Color(0xFF059669) : const Color(0xFFD97706),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.series.availabilityLabel.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),

        // 4. Right Action Bar (ReelShort / DramaBox Style)
        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              // Like Button
              _buildActionButton(
                icon: widget.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: widget.isLiked ? const Color(0xFFE50914) : Colors.white,
                label: widget.isLiked ? 'Liked' : 'Like',
                onTap: widget.onToggleLike,
              ),
              const SizedBox(height: 18),

              // Episodes Drawer Button
              _buildActionButton(
                icon: Icons.format_list_numbered_rounded,
                color: const Color(0xFF00E5FF),
                label: 'Episodes',
                onTap: widget.onOpenEpisodesDrawer,
              ),
              const SizedBox(height: 18),

              // Next Episode Button
              _buildActionButton(
                icon: Icons.skip_next_rounded,
                color: Colors.white,
                label: 'Next',
                onTap: widget.onNextEpisode,
              ),
              const SizedBox(height: 18),

              // Share Button
              _buildActionButton(
                icon: Icons.share_rounded,
                color: Colors.white,
                label: 'Share',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sharing ${widget.series.title} Ep ${widget.episode.episodeNumber}')),
                  );
                },
              ),
            ],
          ),
        ),

        // 5. Bottom Metadata Overlay
        Positioned(
          left: 14,
          right: 80,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.episode.title,
                style: GoogleFonts.outfit(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                widget.episode.description,
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11, height: 1.3),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.swipe_up_rounded, color: Color(0xFF00E5FF), size: 14),
                  const SizedBox(width: 4),
                  const Text(
                    'Swipe up for Next Episode',
                    style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 0.8),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
