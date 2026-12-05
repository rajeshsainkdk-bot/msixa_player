import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../services/shorts_service.dart';
import '../providers/player_provider.dart';
import '../services/language_service.dart';
import '../services/open_ott_resolver_service.dart';

/// ==========================================
/// SCREEN 2: SHORT DRAMA CATEGORY SCREEN
/// Matching UI Reference (Mockup Screen 2)
/// ==========================================
class ShortDramaCategoryScreen extends StatefulWidget {
  final String initialCategory;
  const ShortDramaCategoryScreen({Key? key, this.initialCategory = 'Trending'}) : super(key: key);

  @override
  State<ShortDramaCategoryScreen> createState() => _ShortDramaCategoryScreenState();
}

class _ShortDramaCategoryScreenState extends State<ShortDramaCategoryScreen> {
  late String _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<Map<String, String>> _categories = [
    {'id': 'Trending', 'label': '🔥 Trending', 'icon': '🔥'},
    {'id': 'Romance', 'label': '💜 Romance', 'icon': '💜'},
    {'id': 'Billionaire', 'label': '👑 Billionaire', 'icon': '👑'},
    {'id': 'Revenge', 'label': '⚔️ Revenge', 'icon': '⚔️'},
    {'id': 'Family', 'label': '👥 Family', 'icon': '👥'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _playDrama(ShortDramaSeries series, [int episodeIdx = 0]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShortDramaPlayerScreen(
          series: series,
          initialEpisodeIndex: episodeIdx,
        ),
      ),
    );
  }

  List<ShortDramaSeries> _getFilteredDramas() {
    final list = OpenOttResolverService.viralShortDramas;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      return list.where((d) =>
        d.title.toLowerCase().contains(q) ||
        d.hindiTitle.toLowerCase().contains(q) ||
        d.genre.toLowerCase().contains(q)
      ).toList();
    }
    if (_selectedCategory == 'Trending') {
      return list;
    }
    return list.where((d) => d.genre.toLowerCase().contains(_selectedCategory.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dramas = _getFilteredDramas();
    final featured = OpenOttResolverService.viralShortDramas.first;

    return Scaffold(
      backgroundColor: const Color(0xFF070B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF070B14),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search short dramas...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : Text(
                'Short Drama',
                style: GoogleFonts.syne(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Sub-category Pills (Trending, Romance, Billionaire, Revenge, Family)
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat['id'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat['id']!;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Color(0xFF7C4DFF), Color(0xFF4F46E5)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected ? null : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF00E5FF).withOpacity(0.6) : Colors.white12,
                          width: isSelected ? 1.2 : 0.8,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF7C4DFF).withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        cat['label']!,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 2. Hero Billboard Carousel Spotlight (Screen 2 Mockup)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 185,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Billboard Background Image
                    CachedNetworkImage(
                      imageUrl: featured.posterUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFF141C2E),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white24),
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF141C2E),
                        child: const Center(
                          child: Icon(Icons.movie_filter_rounded, color: Colors.white24, size: 32),
                        ),
                      ),
                    ),

                    // Cinematic Gradient Overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.85),
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                            Colors.black.withOpacity(0.9),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          stops: const [0.0, 0.4, 0.7, 1.0],
                        ),
                      ),
                    ),

                    // Top Indicators (MSIXA Tag & 1/5 counter)
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF007A), Color(0xFF7C4DFF)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'MSIXA EXCLUSIVE',
                              style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '1/5',
                              style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom Content (Title, Subtitle, Watch Now Button)
                    Positioned(
                      bottom: 14,
                      left: 14,
                      right: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            featured.hindiTitle.isNotEmpty ? featured.hindiTitle : featured.title,
                            style: GoogleFonts.syne(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            featured.tagline,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _playDrama(featured),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFF007A), Color(0xFFD80065)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF007A).withOpacity(0.5),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Watch Now',
                                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Dots Indicator
            const SizedBox(height: 10),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 14, height: 4, decoration: BoxDecoration(color: const Color(0xFF00E5FF), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 4),
                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white30, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white30, shape: BoxShape.circle)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. Section Header: Popular Short Dramas (See All >)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Popular Short Dramas',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedCategory = 'Trending');
                    },
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                    child: const Text(
                      'See All >',
                      style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 4. Horizontal Poster Carousel (2:3 Aspect Ratio)
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: dramas.length,
                itemBuilder: (context, index) {
                  final drama = dramas[index];
                  return Container(
                    width: 130,
                    margin: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => _playDrama(drama),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: drama.posterUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => Container(
                                      color: const Color(0xFF141C2E),
                                      child: const Center(
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white24),
                                        ),
                                      ),
                                    ),
                                    errorWidget: (_, __, ___) => Container(
                                      color: const Color(0xFF141C2E),
                                      child: const Center(
                                        child: Icon(Icons.play_circle_outline_rounded, color: Colors.white24, size: 28),
                                      ),
                                    ),
                                  ),
                                  // Top Badge
                                  Positioned(
                                    top: 6,
                                    left: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF7C4DFF).withOpacity(0.9),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'MSIXA HD',
                                        style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  // Gradient Overlay at bottom
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 40,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Views badge
                                  Positioned(
                                    bottom: 6,
                                    right: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.remove_red_eye_rounded, color: Colors.white70, size: 9),
                                          const SizedBox(width: 3),
                                          Text(
                                            drama.views,
                                            style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            drama.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '(${drama.totalEpisodes})',
                            style: const TextStyle(color: Colors.white54, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // 5. Browse by Category Section (4 Gradient Cards)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Browse by Category',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildCategoryCard('Romance', '💖', 'Romance', [const Color(0xFFEC4899), const Color(0xFFBE185D)]),
                  const SizedBox(width: 10),
                  _buildCategoryCard('Billionaire', '👑', 'Billionaire', [const Color(0xFFF59E0B), const Color(0xFFB45309)]),
                  const SizedBox(width: 10),
                  _buildCategoryCard('Revenge', '🔥', 'Revenge', [const Color(0xFFEF4444), const Color(0xFFB91C1C)]),
                  const SizedBox(width: 10),
                  _buildCategoryCard('Family', '👥', 'Family', [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String id, String emoji, String title, List<Color> colors) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = id;
          });
        },
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: colors[0].withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 3),
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ==========================================
/// FULL-SCREEN VERTICAL SHORT DRAMA PLAYER
/// With Swipe Up/Down, Episode Drawer, and Likes
/// ==========================================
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
                      color: isCurrent ? const Color(0xFF00E5FF) : Colors.white.withOpacity(0.08),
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
                          color: isCurrent ? Colors.black : Colors.white70,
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
  VideoPlayerController? _videoController;
  ja.AudioPlayer? _companionAudioPlayer;
  bool _hasCompanionAudio = false;
  bool _companionSyncBusy = false;
  bool _isDisposed = false;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _hasError = false;

  Future<void> _disposeControllers() async {
    _hasCompanionAudio = false;
    final audio = _companionAudioPlayer;
    _companionAudioPlayer = null;
    if (audio != null) {
      try {
        await audio.stop();
      } catch (_) {}
      try {
        await audio.dispose();
      } catch (_) {}
    }
    final video = _videoController;
    _videoController = null;
    if (video != null) {
      try {
        await video.pause();
      } catch (_) {}
      try {
        await video.dispose();
      } catch (_) {}
    }
  }

  Future<bool> _initCompanionAudio(String url) async {
    try {
      final player = ja.AudioPlayer(
        audioLoadConfiguration: const ja.AudioLoadConfiguration(
          androidLoadControl: ja.AndroidLoadControl(
            minBufferDuration: Duration(seconds: 5),
            maxBufferDuration: Duration(seconds: 12),
            bufferForPlaybackDuration: Duration(milliseconds: 1000),
            bufferForPlaybackAfterRebufferDuration: Duration(milliseconds: 2200),
            targetBufferBytes: 512 * 1024,
          ),
        ),
      );
      _companionAudioPlayer = player;
      await player.setAudioSource(
        ja.AudioSource.uri(Uri.parse(url), headers: _buildDramaHeaders(url)),
      );
      if (_isDisposed || !mounted) {
        await player.dispose();
        if (identical(_companionAudioPlayer, player)) _companionAudioPlayer = null;
        return false;
      }
      _hasCompanionAudio = true;
      return true;
    } catch (_) {
      try {
        await _companionAudioPlayer?.dispose();
      } catch (_) {}
      _companionAudioPlayer = null;
      _hasCompanionAudio = false;
      return false;
    }
  }

  void _attachEpisodeListener() {
    final controller = _videoController;
    if (controller == null) return;
    controller.addListener(() {
      if (_isDisposed || !mounted || _videoController != controller) return;
      if (controller.value.hasError) {
        _handleEpisodePlaybackError();
        return;
      }
      if (_hasCompanionAudio && _companionAudioPlayer != null) {
        final audio = _companionAudioPlayer!;
        final vPlaying = controller.value.isPlaying;
        final vBuffering = controller.value.isBuffering;
        if ((!vPlaying || vBuffering) && audio.playing) {
          audio.pause();
        } else if (vPlaying && !vBuffering && !audio.playing) {
          final vPos = controller.value.position.inMilliseconds;
          final aPos = audio.position.inMilliseconds;
          if ((vPos - aPos).abs() > 450 && !_companionSyncBusy) {
            _companionSyncBusy = true;
            audio.seek(Duration(milliseconds: vPos)).whenComplete(() {
              _companionSyncBusy = false;
              if (!_isDisposed && mounted && controller.value.isPlaying && !controller.value.isBuffering) {
                audio.play();
              }
            });
          } else {
            audio.play();
          }
        } else if (vPlaying && !vBuffering && audio.playing && !_companionSyncBusy) {
          final vPos = controller.value.position.inMilliseconds;
          final aPos = audio.position.inMilliseconds;
          if ((vPos - aPos).abs() > 650) {
            _companionSyncBusy = true;
            audio.seek(Duration(milliseconds: vPos)).whenComplete(() => _companionSyncBusy = false);
          }
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _loadEpisodeVideo();
  }

  static Map<String, String> _buildDramaHeaders(String url) {
    final isYt = url.contains('googlevideo.com') || url.contains('youtube.com');
    if (isYt) {
      if (url.contains('c=IOS')) {
        return const {
          'User-Agent': 'com.google.ios.youtube/20.10.4 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
          'Accept': '*/*',
        };
      }
      if (url.contains('c=ANDROID')) {
        return const {
          'User-Agent': 'com.google.android.youtube/20.10.38 (Linux; U; Android 11) gzip',
          'Accept': '*/*',
        };
      }
    }
    return const {
      'User-Agent':
          'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      'Accept': '*/*',
    };
  }

  Future<void> _loadEpisodeVideo() async {
    if (mounted) {
      setState(() {
        _isInitialized = false;
        _hasError = false;
      });
    }
    await _disposeControllers();
    try {
      String? primaryUrl = widget.episode.directStreamUrl;
      String? secondaryUrl;
      String? companionAudioUrl;

      if (primaryUrl == null || primaryUrl.isEmpty) {
        final vId = widget.episode.videoId;
        if (vId != null && vId.isNotEmpty) {
          final resolved = await ShortsService().resolveBestHdStream(vId, 'Dramas');
          primaryUrl = resolved['videoUrl'];
          companionAudioUrl = resolved['audioUrl'];
          secondaryUrl = resolved['fallbackUrl'];
        }
      }

      final candidates = <String>[
        if (primaryUrl != null && primaryUrl.isNotEmpty && primaryUrl.startsWith('http')) primaryUrl,
        if (secondaryUrl != null &&
            secondaryUrl.isNotEmpty &&
            secondaryUrl.startsWith('http') &&
            secondaryUrl != primaryUrl)
          secondaryUrl,
      ];

      bool initialized = false;
      String? activeUrl;
      for (final url in candidates) {
        try {
          _videoController = VideoPlayerController.networkUrl(
            Uri.parse(url),
            httpHeaders: _buildDramaHeaders(url),
          );
          await _videoController!.initialize();
          initialized = true;
          activeUrl = url;
          break;
        } catch (_) {
          try {
            await _videoController?.dispose();
          } catch (_) {}
          _videoController = null;
        }
      }

      if (initialized && activeUrl == primaryUrl && companionAudioUrl != null && companionAudioUrl.isNotEmpty) {
        final audioReady = await _initCompanionAudio(companionAudioUrl);
        if (audioReady && _videoController != null) {
          await _videoController!.setVolume(0.0);
        } else if (secondaryUrl != null && secondaryUrl.isNotEmpty && secondaryUrl != activeUrl) {
          try {
            await _videoController?.dispose();
          } catch (_) {}
          _videoController = VideoPlayerController.networkUrl(
            Uri.parse(secondaryUrl),
            httpHeaders: _buildDramaHeaders(secondaryUrl),
          );
          await _videoController!.initialize();
        }
      }

      if (initialized && !_isDisposed && mounted && _videoController != null) {
        _videoController!.setLooping(true);
        _attachEpisodeListener();
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
        if (widget.isCurrentPage) {
          await _videoController!.play();
          if (_hasCompanionAudio) {
            _companionAudioPlayer?.play();
          }
          setState(() => _isPlaying = true);
        }
      } else if (mounted) {
        setState(() => _hasError = true);
      }
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _handleEpisodePlaybackError() async {
    if (_isDisposed || !mounted || _videoController == null) return;
    try {
      await _disposeControllers();
      final vId = widget.episode.videoId;
      if (vId != null && vId.isNotEmpty) {
        final resolved = await ShortsService().resolveBestHdStream(vId, 'Dramas');
        final retryUrl = resolved['fallbackUrl']?.isNotEmpty == true
            ? resolved['fallbackUrl']!
            : (resolved['videoUrl'] ?? '');
        final retryAudio = resolved['fallbackUrl']?.isNotEmpty == true
            ? null
            : resolved['audioUrl'];
        if (retryUrl.isNotEmpty && retryUrl.startsWith('http')) {
          _videoController = VideoPlayerController.networkUrl(
            Uri.parse(retryUrl),
            httpHeaders: _buildDramaHeaders(retryUrl),
          );
          await _videoController!.initialize();
          if (retryAudio != null && retryAudio.isNotEmpty) {
            final ok = await _initCompanionAudio(retryAudio);
            if (ok) {
              await _videoController!.setVolume(0.0);
            }
          }
          _videoController!.setLooping(true);
          _attachEpisodeListener();
          await _videoController!.play();
          if (_hasCompanionAudio) {
            _companionAudioPlayer?.play();
          }
          if (mounted) {
            setState(() {
              _hasError = false;
              _isInitialized = true;
              _isPlaying = true;
            });
          }
          return;
        }
      }
      if (mounted) setState(() => _hasError = true);
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void didUpdateWidget(covariant _VerticalEpisodeItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCurrentPage != widget.isCurrentPage && _videoController != null && _isInitialized) {
      if (widget.isCurrentPage) {
        _videoController!.play();
        if (_hasCompanionAudio) _companionAudioPlayer?.play();
        setState(() => _isPlaying = true);
      } else {
        _videoController!.pause();
        if (_hasCompanionAudio) _companionAudioPlayer?.pause();
        setState(() => _isPlaying = false);
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposeControllers();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_videoController == null || !_isInitialized) return;
    if (_videoController!.value.isPlaying) {
      _videoController!.pause();
      if (_hasCompanionAudio) _companionAudioPlayer?.pause();
      setState(() => _isPlaying = false);
    } else {
      _videoController!.play();
      if (_hasCompanionAudio) _companionAudioPlayer?.play();
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayPause,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // 1. Native In-App Video Frame respecting natural portrait/landscape aspect ratio
          if (_isInitialized && _videoController != null)
            SizedBox.expand(
              child: FittedBox(
                fit: (_videoController!.value.size.height >= _videoController!.value.size.width)
                    ? BoxFit.cover
                    : BoxFit.contain,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            )
          else if (_hasError)
            Container(
              color: const Color(0xFF070B14),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.white54, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load episode stream',
                      style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                      ),
                      onPressed: _loadEpisodeVideo,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              color: const Color(0xFF070B14),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF00E5FF)),
                    const SizedBox(height: 14),
                    Text(
                      'Loading Episode ${widget.episode.episodeNumber}...',
                      style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

          // Play/Pause Center Indicator
          if (_isInitialized && !_isPlaying)
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
              ),
            ),

          // Bottom Progress Scrubber
          if (_isInitialized && _videoController != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _videoController!,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: Color(0xFF00E5FF),
                  bufferedColor: Colors.white24,
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),

        // 3. Top Gradient with Back Button & Episode Number
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12,
              right: 16,
              bottom: 24,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.series.title,
                        style: GoogleFonts.syne(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Ep ${widget.episode.episodeNumber} of ${widget.series.episodes.length}',
                        style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                // Episodes Drawer Button
                GestureDetector(
                  onTap: widget.onOpenEpisodesDrawer,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.video_collection_outlined, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Episodes',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 4. Right Side Action Floating Bar (Like, Episodes, Next)
        Positioned(
          right: 12,
          bottom: 80,
          child: Column(
            children: [
              // Like
              GestureDetector(
                onTap: widget.onToggleLike,
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Icon(
                        widget.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: widget.isLiked ? const Color(0xFFFF007A) : Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text('Like', style: TextStyle(color: Colors.white, fontSize: 10)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Episodes
              GestureDetector(
                onTap: widget.onOpenEpisodesDrawer,
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Icon(Icons.playlist_play_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(height: 3),
                    const Text('Episodes', style: TextStyle(color: Colors.white, fontSize: 10)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Next Episode
              GestureDetector(
                onTap: widget.onNextEpisode,
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E5FF).withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF00E5FF)),
                      ),
                      child: const Icon(Icons.arrow_downward_rounded, color: Color(0xFF00E5FF), size: 22),
                    ),
                    const SizedBox(height: 3),
                    const Text('Next Ep', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
}
