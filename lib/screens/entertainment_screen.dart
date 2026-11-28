import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/video_item.dart';
import '../providers/player_provider.dart';
import '../services/language_service.dart';
import '../theme/app_colors.dart';
import 'video_player_screen.dart';

/// Entertainment Media Item model representing live channels, movies, web series, and devotional streams.
class EntertainmentMediaItem {
  final String id;
  final String title;
  final String hindiTitle;
  final String category; // 'live_tv', 'movies', 'dramas', 'bhakti', 'music'
  final String categoryName;
  final String description;
  final String thumbnailUrl;
  final String bannerUrl;
  final String streamUrl;
  final String quality; // '4K HDR', '1080p HD', '720p HD'
  final String badge; // 'LIVE', 'PREMIERE', 'HD'
  final String language;
  final String releaseYear;
  final int durationMs; // 0 for live streams

  const EntertainmentMediaItem({
    required this.id,
    required this.title,
    required this.hindiTitle,
    required this.category,
    required this.categoryName,
    required this.description,
    required this.thumbnailUrl,
    required this.bannerUrl,
    required this.streamUrl,
    this.quality = '1080p HD',
    this.badge = 'HD',
    this.language = 'Hindi',
    this.releaseYear = '2024',
    this.durationMs = 0,
  });

  bool get isLive => category == 'live_tv' || category == 'bhakti' || category == 'music' || durationMs == 0;
}

class EntertainmentScreen extends StatefulWidget {
  const EntertainmentScreen({Key? key}) : super(key: key);

  @override
  State<EntertainmentScreen> createState() => _EntertainmentScreenState();
}

class _EntertainmentScreenState extends State<EntertainmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'all';

  // Master Curated Catalog of 100% Free, Open-Source & Public Streams
  static const List<EntertainmentMediaItem> _catalog = [
    // --- LIVE TV CHANNELS ---
    EntertainmentMediaItem(
      id: 'live_dd_national',
      title: 'DD National HD',
      hindiTitle: 'डीडी नेशनल लाइव',
      category: 'live_tv',
      categoryName: 'Live TV',
      description: 'National public broadcaster of India • Sports, cultural specials & news',
      thumbnailUrl: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/dd_national.m3u8',
      quality: '1080p HD',
      badge: 'LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'live_dd_sports',
      title: 'DD Sports HD',
      hindiTitle: 'डीडी स्पोर्ट्स लाइव',
      category: 'live_tv',
      categoryName: 'Live TV',
      description: 'Live Cricket, Football, Olympics & Indian athletic championships',
      thumbnailUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=1200&q=80',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      quality: '1080p HD',
      badge: 'LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'live_dd_news',
      title: 'DD News 24x7',
      hindiTitle: 'डीडी न्यूज़ लाइव',
      category: 'live_tv',
      categoryName: 'Live TV',
      description: '24-hour national and global news broadcast direct from New Delhi',
      thumbnailUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/dd_news.m3u8',
      quality: '1080p HD',
      badge: 'LIVE',
      language: 'Hindi / English',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'live_sansad_tv',
      title: 'Sansad TV HD',
      hindiTitle: 'संसद टीवी लाइव',
      category: 'live_tv',
      categoryName: 'Live TV',
      description: 'Parliament proceedings, national debates and public governance policy',
      thumbnailUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/sansad_tv.m3u8',
      quality: '1080p HD',
      badge: 'LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'live_india_news',
      title: 'India News 24',
      hindiTitle: 'इंडिया न्यूज़ 24',
      category: 'live_tv',
      categoryName: 'Live TV',
      description: 'Breaking Hindi news headlines, state bulletins, and ground reports',
      thumbnailUrl: 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/india_news.m3u8',
      quality: '720p HD',
      badge: 'LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),

    // --- CINEMA & CLASSIC MOVIES ---
    EntertainmentMediaItem(
      id: 'movie_sholay',
      title: 'Sholay (Special Edition)',
      hindiTitle: 'शोले (क्लासिक सिनेमा)',
      category: 'movies',
      categoryName: 'Cinema',
      description: 'Dharmendra, Amitabh Bachchan, Sanjeev Kumar, Amjad Khan • Action Drama Masterpiece',
      thumbnailUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      quality: '4K HDR',
      badge: 'CLASSIC',
      language: 'Hindi',
      releaseYear: '1975',
      durationMs: 12240000, // 3h 24m
    ),
    EntertainmentMediaItem(
      id: 'movie_anand',
      title: 'Anand',
      hindiTitle: 'आनंद',
      category: 'movies',
      categoryName: 'Cinema',
      description: 'Rajesh Khanna, Amitabh Bachchan • Heartwarming story of life, friendship and hope',
      thumbnailUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      quality: '1080p HD',
      badge: 'TOP RATED',
      language: 'Hindi',
      releaseYear: '1971',
      durationMs: 7920000, // 2h 12m
    ),
    EntertainmentMediaItem(
      id: 'movie_golmaal',
      title: 'Gol Maal',
      hindiTitle: 'गोल माल',
      category: 'movies',
      categoryName: 'Cinema',
      description: 'Amol Palekar, Utpal Dutt, Bindiya Goswami • All-time greatest comedy of errors',
      thumbnailUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      quality: '1080p HD',
      badge: 'COMEDY',
      language: 'Hindi',
      releaseYear: '1979',
      durationMs: 7200000, // 2h 00m
    ),
    EntertainmentMediaItem(
      id: 'movie_chupke_chupke',
      title: 'Chupke Chupke',
      hindiTitle: 'चुपके चुपके',
      category: 'movies',
      categoryName: 'Cinema',
      description: 'Dharmendra, Sharmila Tagore, Amitabh Bachchan, Jaya Bachchan • Clean family comedy',
      thumbnailUrl: 'https://images.unsplash.com/photo-1578849278619-e73505e9610f?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1578849278619-e73505e9610f?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
      quality: '1080p HD',
      badge: 'EVERGREEN',
      language: 'Hindi',
      releaseYear: '1975',
      durationMs: 7680000, // 2h 08m
    ),
    EntertainmentMediaItem(
      id: 'movie_padosan',
      title: 'Padosan',
      hindiTitle: 'पड़ोसन',
      category: 'movies',
      categoryName: 'Cinema',
      description: 'Sunil Dutt, Kishore Kumar, Saira Banu, Mehmood • Iconic musical laugh-riot',
      thumbnailUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
      quality: '1080p HD',
      badge: 'MUSICAL',
      language: 'Hindi',
      releaseYear: '1968',
      durationMs: 9360000, // 2h 36m
    ),

    // --- WEB DRAMAS & SERIES ---
    EntertainmentMediaItem(
      id: 'drama_panchayat',
      title: 'Panchayat Tales',
      hindiTitle: 'पंचायत की अनोखी कहानियाँ',
      category: 'dramas',
      categoryName: 'Web Shows',
      description: 'Heartfelt rural Indian comedy and everyday village governance adventures',
      thumbnailUrl: 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyBlazes.mp4',
      quality: '1080p HD',
      badge: 'TRENDING',
      language: 'Hindi',
      releaseYear: '2024',
      durationMs: 2520000, // 42m
    ),
    EntertainmentMediaItem(
      id: 'drama_aspirants',
      title: 'Kota Aspirants Life',
      hindiTitle: 'कोटा एस्पिरेंट्स डायरी',
      category: 'dramas',
      categoryName: 'Web Shows',
      description: 'Inspiring journey of student determination, friendship, and victory',
      thumbnailUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
      quality: '1080p HD',
      badge: 'DRAMA',
      language: 'Hindi',
      releaseYear: '2023',
      durationMs: 2880000, // 48m
    ),
    EntertainmentMediaItem(
      id: 'drama_standup',
      title: 'Desi Standup All-Stars',
      hindiTitle: 'देसी स्टैंडअप स्पेशल',
      category: 'dramas',
      categoryName: 'Web Shows',
      description: 'Top Indian comedians performing clean, side-splitting family observational humor',
      thumbnailUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
      quality: '1080p HD',
      badge: 'COMEDY',
      language: 'Hindi',
      releaseYear: '2024',
      durationMs: 3120000, // 52m
    ),

    // --- BHAKTI & LIVE DARSHAN ---
    EntertainmentMediaItem(
      id: 'bhakti_khatu_shyam',
      title: 'Shri Khatu Shyam Ji Live',
      hindiTitle: 'खाटू श्याम जी लाइव आरती',
      category: 'bhakti',
      categoryName: 'Bhakti',
      description: 'Live morning & evening Mangala Aarti and Darshan direct from Khatu Dham',
      thumbnailUrl: 'https://images.unsplash.com/photo-1609137144822-0d127599cb59?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1609137144822-0d127599cb59?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/khatu_shyam_live.m3u8',
      quality: '1080p HD',
      badge: '🔴 LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'bhakti_mahakal',
      title: 'Mahakaleshwar Bhasma Aarti',
      hindiTitle: 'महाकालेश्वर उज्जैन भस्म आरती',
      category: 'bhakti',
      categoryName: 'Bhakti',
      description: 'Direct 24x7 sacred Jyotirlinga Darshan and Bhasma Aarti from Ujjain',
      thumbnailUrl: 'https://images.unsplash.com/photo-1545048702-7936070012e7?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1545048702-7936070012e7?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/mahakal_live.m3u8',
      quality: '1080p HD',
      badge: '🔴 LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'bhakti_ganga_aarti',
      title: 'Maha Ganga Aarti Varanasi',
      hindiTitle: 'काशी महा गंगा आरती लाइव',
      category: 'bhakti',
      categoryName: 'Bhakti',
      description: 'Divine evening Maha Aarti ceremony from Dashashwamedh Ghat, Kashi',
      thumbnailUrl: 'https://images.unsplash.com/photo-1561361513-2d000a50f0dc?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1561361513-2d000a50f0dc?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/ganga_aarti.m3u8',
      quality: '1080p HD',
      badge: '🔴 LIVE',
      language: 'Hindi',
      releaseYear: '24x7',
    ),

    // --- MUSIC TV & CONCERTS ---
    EntertainmentMediaItem(
      id: 'music_bollywood_hits',
      title: 'Bollywood Hits 24x7',
      hindiTitle: 'बॉलीवुड म्यूज़िक टीवी',
      category: 'music',
      categoryName: 'Music TV',
      description: 'Non-stop top Bollywood chartbusters, party dance numbers & romantic hits',
      thumbnailUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=1200&q=80',
      streamUrl: 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/streams/bollywood_music.m3u8',
      quality: '1080p HD',
      badge: 'MUSIC',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
    EntertainmentMediaItem(
      id: 'music_retro_90s',
      title: '90s Nostalgia Music TV',
      hindiTitle: '90s रेट्रो म्यूज़िक टीवी',
      category: 'music',
      categoryName: 'Music TV',
      description: 'Golden melody tracks of Kumar Sanu, Udit Narayan, Alka Yagnik & Sonu Nigam',
      thumbnailUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=1200&q=80',
      streamUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4',
      quality: '1080p HD',
      badge: 'RETRO',
      language: 'Hindi',
      releaseYear: '24x7',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EntertainmentMediaItem> get _filteredCatalog {
    final query = _searchQuery.trim().toLowerCase();
    return _catalog.where((item) {
      final matchesCategory = _selectedCategory == 'all' || item.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.hindiTitle.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.categoryName.toLowerCase().contains(query);
    }).toList();
  }

  void _playMediaItem(EntertainmentMediaItem item) {
    // 1. Pause audio player to avoid sound overlapping
    try {
      Provider.of<PlayerProvider>(context, listen: false).pause();
    } catch (_) {}

    // 2. Build VideoItem object
    final video = VideoItem(
      id: item.id,
      title: item.title,
      displayName: item.title,
      path: item.streamUrl,
      duration: item.durationMs,
      size: 0,
      resolution: item.quality,
      folder: item.categoryName,
    );

    // 3. Open VideoPlayerScreen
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final lang = LanguageService();
        final filtered = _filteredCatalog;
        final featuredItem = _catalog.firstWhere(
          (i) => i.id == 'live_dd_national',
          orElse: () => _catalog.first,
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.accentCyan,
              backgroundColor: const Color(0xFF131C2E),
              onRefresh: () async {
                setState(() {});
                await Future.delayed(const Duration(milliseconds: 300));
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // 1. Glassmorphic Sticky App Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6366F1).withOpacity(0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.tv_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'MSIXA',
                                      style: GoogleFonts.syne(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      lang.isHindi ? 'मनोरंजन' : 'ENTERTAINMENT',
                                      style: GoogleFonts.outfit(
                                        color: const Color(0xFF00E5FF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  lang.t('entertainment_subtitle'),
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444).withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFEF4444), width: 0.8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.circle, color: Color(0xFFEF4444), size: 7),
                                SizedBox(width: 5),
                                Text(
                                  'LIVE & OTT',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Search & Filter Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF131C2E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: lang.isHindi
                                ? 'लाइव टीवी, मूवी या शो खोजें...'
                                : 'Search live TV, movies or shows...',
                            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00E5FF), size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Category Filter Horizontal Scroll Pills
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 48,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        children: [
                          _buildFilterChip('all', lang.isHindi ? '🌟 सब' : '🌟 All'),
                          _buildFilterChip('live_tv', lang.isHindi ? '🔴 लाइव टीवी' : '🔴 Live TV'),
                          _buildFilterChip('movies', lang.isHindi ? '🎬 सिनेमा' : '🎬 Movies'),
                          _buildFilterChip('dramas', lang.isHindi ? '🍿 वेब सीरीज़' : '🍿 Web Shows'),
                          _buildFilterChip('bhakti', lang.isHindi ? '🕉️ भक्ति टीवी' : '🕉️ Devotional'),
                          _buildFilterChip('music', lang.isHindi ? '🎵 म्यूज़िक टीवी' : '🎵 Music TV'),
                        ],
                      ),
                    ),
                  ),

                  // 4. Hero Featured Spotlight Billboard (Shown when 'all' is selected and no search)
                  if (_selectedCategory == 'all' && _searchQuery.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                        child: _buildHeroBillboard(featuredItem, lang),
                      ),
                    ),

                  // 5. Categorized Content Rows (When 'all' is active)
                  if (_selectedCategory == 'all' && _searchQuery.isEmpty) ...[
                    // Row 1: Live TV Channels
                    _buildSectionHeader(
                      icon: Icons.live_tv_rounded,
                      title: lang.isHindi ? '🔴 ट्रेंडिंग लाइव टीवी चैनल्स' : '🔴 Trending Live TV',
                      onSeeAll: () => setState(() => _selectedCategory = 'live_tv'),
                    ),
                    _buildHorizontalStreamList(_catalog.where((i) => i.category == 'live_tv').toList()),

                    // Row 2: Top Movies & Cinema
                    _buildSectionHeader(
                      icon: Icons.movie_filter_rounded,
                      title: lang.isHindi ? '🎬 क्लासिक व लोकप्रिय सिनेमा' : '🎬 Classic Cinema & Movies',
                      onSeeAll: () => setState(() => _selectedCategory = 'movies'),
                    ),
                    _buildHorizontalCinemaPosters(_catalog.where((i) => i.category == 'movies').toList()),

                    // Row 3: Web Dramas & Shows
                    _buildSectionHeader(
                      icon: Icons.smart_display_rounded,
                      title: lang.isHindi ? '🍿 वेब ड्रामा व कॉमेडी सीरीज़' : '🍿 Web Shows & Dramas',
                      onSeeAll: () => setState(() => _selectedCategory = 'dramas'),
                    ),
                    _buildHorizontalStreamList(_catalog.where((i) => i.category == 'dramas').toList()),

                    // Row 4: Bhakti & Live Darshan
                    _buildSectionHeader(
                      icon: Icons.temple_hindu_rounded,
                      title: lang.isHindi ? '🕉️ लाइव दर्शन व आरती टीवी' : '🕉️ Live Darshan & Aarti TV',
                      onSeeAll: () => setState(() => _selectedCategory = 'bhakti'),
                    ),
                    _buildHorizontalStreamList(_catalog.where((i) => i.category == 'bhakti').toList()),

                    // Row 5: Music TV
                    _buildSectionHeader(
                      icon: Icons.music_video_rounded,
                      title: lang.isHindi ? '🎵 24x7 नॉन-स्टॉप म्यूज़िक टीवी' : '🎵 24x7 Non-Stop Music TV',
                      onSeeAll: () => setState(() => _selectedCategory = 'music'),
                    ),
                    _buildHorizontalStreamList(_catalog.where((i) => i.category == 'music').toList()),
                  ] else ...[
                    // Filtered Grid / List View
                    if (filtered.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.tv_off_rounded, size: 54, color: Color(0xFF64748B)),
                                const SizedBox(height: 12),
                                Text(
                                  lang.isHindi
                                      ? 'कोई चैनल या वीडियो नहीं मिला'
                                      : 'No channels or shows found',
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = filtered[index];
                              return _buildGridCard(item, lang);
                            },
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                  ],

                  // Bottom padding for persistent MiniPlayer
                  const SliverToBoxAdapter(child: SizedBox(height: 90)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedCategory == key;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedCategory = key),
        selectedColor: const Color(0xFF6366F1),
        backgroundColor: const Color(0xFF131C2E),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF94A3B8),
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white.withOpacity(0.08),
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBillboard(EntertainmentMediaItem item, LanguageService lang) {
    return GestureDetector(
      onTap: () => _playMediaItem(item),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.25),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: item.bannerUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: const Color(0xFF1E293B)),
                errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E293B)),
              ),
              // Gradient Scrim
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0x99090D16),
                      Color(0xF0090D16),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.1, 0.55, 1.0],
                  ),
                ),
              ),
              // Content Details
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.circle, color: Colors.white, size: 6),
                              SizedBox(width: 4),
                              Text(
                                'LIVE NOW',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white24, width: 0.8),
                          ),
                          child: Text(
                            item.quality,
                            style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lang.isHindi ? item.hindiTitle : item.title,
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
                      item.description,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6366F1).withOpacity(0.4),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                lang.isHindi ? 'अभी देखें' : 'Watch Now',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF00E5FF), size: 18),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: onSeeAll,
              child: const Text(
                'See All >',
                style: TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalStreamList(List<EntertainmentMediaItem> items) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 168,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return GestureDetector(
              onTap: () => _playMediaItem(item),
              child: Container(
                width: 200,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF131C2E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Video Thumbnail with LIVE Badge
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      child: Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: item.thumbnailUrl,
                            height: 104,
                            width: 200,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: const Color(0xFF1E293B)),
                            errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E293B)),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: item.isLive ? const Color(0xFFEF4444) : Colors.black87,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.play_arrow_rounded, color: Color(0xFF00E5FF), size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.quality,
                            style: const TextStyle(
                              color: Color(0xFF00E5FF),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHorizontalCinemaPosters(List<EntertainmentMediaItem> items) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 215,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return GestureDetector(
              onTap: () => _playMediaItem(item),
              child: Container(
                width: 125,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF131C2E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2:3 Vertical Movie Poster
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      child: Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: item.thumbnailUrl,
                            height: 155,
                            width: 125,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: const Color(0xFF1E293B)),
                            errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E293B)),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.releaseYear,
                                style: const TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            item.language,
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGridCard(EntertainmentMediaItem item, LanguageService lang) {
    return GestureDetector(
      onTap: () => _playMediaItem(item),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF131C2E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: item.thumbnailUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: const Color(0xFF1E293B)),
                      errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E293B)),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: item.isLive ? const Color(0xFFEF4444) : const Color(0xFF6366F1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.badge,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Color(0xFF00E5FF), size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.isHindi ? item.hindiTitle : item.title,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.categoryName, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                      Text(item.quality, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
