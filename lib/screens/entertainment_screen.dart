import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/player_provider.dart';
import '../services/language_service.dart';
import '../services/open_ott_resolver_service.dart';
import 'ott_player_screen.dart';
import 'short_dramas_screen.dart';

/// Playback Type as required by MSIXA Entertainment BRD ENT-05
enum PlaybackType {
  freeEmbed,    // Verified in-app embed (YouTube / direct stream)
  hlsNative,    // Verified native ExoPlayer stream (Live TV)
  providerLink, // Premium title: opens official provider app/site via deep link
}

/// Episode Model for Multi-Episode Web Series & Shows
class EntertainmentEpisode {
  final int episodeNumber;
  final String title;
  final String hindiTitle;
  final String duration;
  final String description;
  final String thumbnailUrl;
  final String? youtubeId;
  final String? streamUrl;

  const EntertainmentEpisode({
    required this.episodeNumber,
    required this.title,
    required this.hindiTitle,
    required this.duration,
    required this.description,
    required this.thumbnailUrl,
    this.youtubeId,
    this.streamUrl,
  });
}

/// Master Entertainment Title Model (BRD Section 03 & 05 Standard)
class EntertainmentTitle {
  final String id;
  final String title;
  final String hindiTitle;
  final String category; // 'movies', 'ott', 'short_dramas', 'tv_shows', 'live_tv', 'anime', 'kids', 'documentary'
  final String categoryLabel;
  final String language; // 'Hindi', 'English', 'Tamil', 'Telugu', 'Punjabi', 'Korean'
  final String tagline;
  final String description;
  final String cast;
  final String director;
  final String ageRating; // 'U/A 13+', 'U/A 16+', 'U', 'A'
  final String releaseYear;
  final String durationOrSeasons;
  final String quality; // '4K Ultra HD', '1080p HD'
  final String posterUrl;
  final String bannerUrl;
  final String providerName; // 'YouTube', 'ShortMax', 'ReelShort', 'Netflix', 'JioHotstar', 'Prime Video', 'ZEE5', 'JioCinema'
  final PlaybackType playbackType;
  final String? officialUrl; // Deep link URL for official provider
  final String availabilityLabel; // 'Watch Free', 'Watch on Netflix', 'Watch on JioHotstar', 'Watch on Prime Video'
  final String? youtubeId;
  final String? streamUrl;
  final bool isLive;
  final String viewerCount;
  final List<EntertainmentEpisode>? episodes;

  const EntertainmentTitle({
    required this.id,
    required this.title,
    required this.hindiTitle,
    required this.category,
    required this.categoryLabel,
    this.language = 'Hindi',
    required this.tagline,
    required this.description,
    required this.cast,
    required this.director,
    this.ageRating = 'U/A 13+',
    this.releaseYear = '2024',
    this.durationOrSeasons = '2h 15m',
    this.quality = '1080p HD',
    required this.posterUrl,
    required this.bannerUrl,
    this.providerName = 'YouTube',
    this.playbackType = PlaybackType.freeEmbed,
    this.officialUrl,
    this.availabilityLabel = 'Watch Free',
    this.youtubeId,
    this.streamUrl,
    this.isLive = false,
    this.viewerCount = '15.4K',
    this.episodes,
  });
}

class EntertainmentScreen extends StatefulWidget {
  const EntertainmentScreen({Key? key}) : super(key: key);

  @override
  State<EntertainmentScreen> createState() => _EntertainmentScreenState();
}

class _EntertainmentScreenState extends State<EntertainmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _activeCategory = 'all';
  String _activeLanguage = 'all';

  // Persistence (BRD ENT-07)
  final Set<String> _myList = {};
  final List<String> _history = [];
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadLocalPreferences();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedWatchlist = prefs.getStringList('msixa_entertainment_watchlist') ?? [];
      final savedHistory = prefs.getStringList('msixa_entertainment_history') ?? [];
      if (mounted) {
        setState(() {
          _myList.addAll(savedWatchlist);
          _history.addAll(savedHistory);
          _prefsLoaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _prefsLoaded = true);
    }
  }

  Future<void> _saveWatchlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('msixa_entertainment_watchlist', _myList.toList());
    } catch (_) {}
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('msixa_entertainment_history', _history);
    } catch (_) {}
  }

  void _addToHistory(String titleId) {
    setState(() {
      _history.remove(titleId);
      _history.insert(0, titleId);
      if (_history.length > 25) _history.removeLast();
    });
    _saveHistory();
  }

  void _clearHistory() {
    setState(() {
      _history.clear();
    });
    _saveHistory();
  }

  void _toggleMyList(String id) {
    setState(() {
      if (_myList.contains(id)) {
        _myList.remove(id);
      } else {
        _myList.add(id);
      }
    });
    _saveWatchlist();
  }

  // ==========================================
  // MASTER VERIFIED CURATED ENTERTAINMENT CATALOG
  // Categorized according to BRD ENT-02 & ENT-05
  // ==========================================
  static const List<EntertainmentTitle> _catalog = [
    // ----------------------------------------------------
    // 1. WEB SERIES & TV SHOWS (100% Real Verified Episodes)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'series_aspirants',
      title: 'Aspirants (एस्पिरेंट्स - TVF)',
      hindiTitle: 'एस्पिरेंट्स - यूपीएससी का सपना',
      category: 'tv_shows',
      categoryLabel: 'Web Series',
      language: 'Hindi',
      tagline: '#1 in Series in India Today',
      description: 'The iconic journey of three friends — Abhilash, Guri, and SK — preparing for the UPSC examination in Old Rajinder Nagar, Delhi, and how ambition shapes their adult friendships.',
      cast: 'Naveen Kasturia, Shivankit Singh Parihar, Abhilash Thapliyal, Sunny Hinduja',
      director: 'Apoorv Singh Karki (TVF)',
      ageRating: 'U/A 16+',
      releaseYear: '2024',
      durationOrSeasons: '3 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=1200&q=80',
      providerName: 'YouTube Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: '0Kl1ucZuSZ8',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Episode 1: UPSC - Optional Me Kya Hai?',
          hindiTitle: 'एपिसोड 1: यूपीएससी - ऑप्शनल में क्या है?',
          duration: '45m',
          description: 'Abhilash arrives in Old Rajinder Nagar and faces the ultimate dilemma of choosing his UPSC optional subject.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=600&q=80',
          youtubeId: '0Kl1ucZuSZ8',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Episode 2: Teacher Sahi Hona Chahiye',
          hindiTitle: 'एपिसोड 2: टीचर सही होना चाहिए',
          duration: '43m',
          description: 'Looking for the right mentor, the friends encounter unconventional teaching philosophies and Sandeep Bhaiya.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=600&q=80',
          youtubeId: '7xdt3z85hu4',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Episode 3: Positive Approach Rakh Yaar',
          hindiTitle: 'एपिसोड 3: पॉजिटिव अप्रोच रख यार',
          duration: '44m',
          description: 'Exam stress begins taking a toll on health and personal relationships as the prelims draw closer.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=600&q=80',
          youtubeId: 'WeWXC_ivl5s',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_kota_factory',
      title: 'Kota Factory (कोटा फैक्ट्री - TVF)',
      hindiTitle: 'कोटा फैक्ट्री - द स्टूडेंट जर्नी',
      category: 'tv_shows',
      categoryLabel: 'Web Series',
      language: 'Hindi',
      tagline: 'Top 10 in India Today',
      description: 'Dedicated to the struggles, friendships, and dreams of students in Kota coaching centers. Follows 16-year-old Vaibhav as he navigates intense competition guided by the beloved Jeetu Bhaiya.',
      cast: 'Mayur More, Jitendra Kumar, Ranjan Raj, Revathi Pillai, Alam Khan',
      director: 'Raghav Subbu (TVF)',
      ageRating: 'U/A 13+',
      releaseYear: '2023',
      durationOrSeasons: '3 Episodes',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=1200&q=80',
      providerName: 'YouTube Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'JWbnEt3xuos',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Episode 1: Inventory',
          hindiTitle: 'एपिसोड 1: इन्वेंटरी और बैच आवंटन',
          duration: '45m',
          description: 'Vaibhav arrives in Kota and faces rejection at top institutes before landing in Prodigy coaching.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=600&q=80',
          youtubeId: 'JWbnEt3xuos',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Episode 2: Assembly Line',
          hindiTitle: 'एपिसोड 2: असेंबली लाइन और फॉर्मूले',
          duration: '41m',
          description: 'Struggling with inorganic chemistry, Vaibhav finds unconventional advice from Jeetu Bhaiya.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=600&q=80',
          youtubeId: 'zW-fcAGzEew',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Episode 3: Optimization',
          hindiTitle: 'एपिसोड 3: ऑप्टिमाइजेशन और नींद का गणित',
          duration: '42m',
          description: 'Managing 24 hours of routine, test series, and friend circle optimizations.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&q=80',
          youtubeId: 'gIwgSpEg6ZY',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_dhindora',
      title: 'Dhindora (ढिंढोरा - भुवन बाम)',
      hindiTitle: 'ढिंढोरा - BB Ki Vines ओरिजिनल्स',
      category: 'tv_shows',
      categoryLabel: 'Web Series',
      language: 'Hindi',
      tagline: 'Record-Breaking Comedy Drama',
      description: 'A regular middle-class family wins a lottery worth 11 crores, causing chaos, hilarious family misunderstandings, and opportunistic neighbors to descend.',
      cast: 'Bhuvan Bam, Gayatri Bhardwaj, Anup Soni, Rajesh Tailang',
      director: 'Himank Gaur',
      ageRating: 'U/A 13+',
      releaseYear: '2023',
      durationOrSeasons: '7 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=1200&q=80',
      providerName: 'BB Ki Vines Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'Y_2y4y0kQig',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Episode 1: Lag Gayi',
          hindiTitle: 'एपिसोड 1: लग गई (11 करोड़ की लॉटरी)',
          duration: '22m',
          description: 'Bablu ji buys a lottery ticket on the way home, completely turning his simple life upside down.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=600&q=80',
          youtubeId: 'Y_2y4y0kQig',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Episode 2: Baasi Roti',
          hindiTitle: 'एपिसोड 2: बासी रोटी और नए रिश्तेदार',
          duration: '24m',
          description: 'News breaks across the colony, and long-lost relatives suddenly arrive offering warm hugs.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=600&q=80',
          youtubeId: '7oKiAPIJ7nU',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Episode 3: Nano Thug Lenge',
          hindiTitle: 'एपिसोड 3: नैनो ठग लेंगे',
          duration: '25m',
          description: 'Financiers and local fixers promise to double the lottery payout before taxation.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=600&q=80',
          youtubeId: '-7WqO6gi8H0',
        ),
        EntertainmentEpisode(
          episodeNumber: 4,
          title: 'Episode 4: Saste Sherlock',
          hindiTitle: 'एपिसोड 4: सस्ते शरलॉक होम्स',
          duration: '23m',
          description: 'Titu Mama initiates his own hilarious detective investigation to secure the physical ticket.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?w=600&q=80',
          youtubeId: 'Q9bsSQgBanc',
        ),
        EntertainmentEpisode(
          episodeNumber: 5,
          title: 'Episode 5: Erection In Progress',
          hindiTitle: 'एपिसोड 5: नए घर के सपने',
          duration: '26m',
          description: 'Lavish apartment brochures and car dealerships arrive at the front door.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=600&q=80',
          youtubeId: 'JalYXTCm-pc',
        ),
        EntertainmentEpisode(
          episodeNumber: 6,
          title: 'Episode 6: DTYDHTB',
          hindiTitle: 'एपिसोड 6: सच का सामना',
          duration: '27m',
          description: 'Secrets between family members surface just hours before claiming the prize.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=600&q=80',
          youtubeId: 'A0wcdnzzyIE',
        ),
        EntertainmentEpisode(
          episodeNumber: 7,
          title: 'Episode 7: Toota Ek Taara',
          hindiTitle: 'एपिसोड 7: टूटा एक तारा',
          duration: '28m',
          description: 'A sudden tragic turn of events reminds everyone of the true value of family over wealth.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=600&q=80',
          youtubeId: 'HHQ68FnjAvY',
        ),
      ],
    ),

    // ----------------------------------------------------
    // 2. MOVIES (100% Free Verified Cinema & Blockbusters)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'movie_andaz_apna_apna',
      title: 'Andaz Apna Apna (अंदाज़ अपना अपना 4K)',
      hindiTitle: 'अंदाज़ अपना अपना - अमर प्रेम कॉमेडी',
      category: 'movies',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: '#1 All-Time Cult Comedy Masterpiece',
      description: 'Two middle-class dreamers Amar and Prem compete to win the hand of a wealthy heiress Raveena, but find themselves entangled with notorious criminal mastermind Crime Master Gogo.',
      cast: 'Aamir Khan, Salman Khan, Raveena Tandon, Karisma Kapoor, Paresh Rawal, Shakti Kapoor',
      director: 'Rajkumar Santoshi',
      ageRating: 'U',
      releaseYear: '1994',
      durationOrSeasons: '2h 40m',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=1200&q=80',
      providerName: 'YouTube Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'A2SrzL0p70w',
    ),
    EntertainmentTitle(
      id: 'movie_phir_hera_pheri',
      title: 'Phir Hera Pheri (फिर हेरा फेरी)',
      hindiTitle: 'फिर हेरा फेरी - 21 दिन में पैसा डबल',
      category: 'movies',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: 'Babu Bhaiya, Raju & Shyam Comedy Gold',
      description: 'Raju, Shyam, and Babu Bhaiya fall for a double-your-money scam and lose all their fortune. To repay dangerous gangsters, they embark on a crazy burglary heist.',
      cast: 'Akshay Kumar, Suniel Shetty, Paresh Rawal, Bipasha Basu, Rimi Sen, Johnny Lever, Rajpal Yadav',
      director: 'Neeraj Vora (Shemaroo Comedy)',
      ageRating: 'U/A 13+',
      releaseYear: '2006',
      durationOrSeasons: '2h 33m',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200&q=80',
      providerName: 'Shemaroo Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'TmxYlA26Jr4',
    ),
    EntertainmentTitle(
      id: 'movie_dhamaal',
      title: 'Dhamaal (धमाल)',
      hindiTitle: 'धमाल - 10 करोड़ का खजाना',
      category: 'movies',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: 'W Ke Neeche 10 Crore Hai',
      description: 'Four lazy good-for-nothing friends learn the location of a buried hidden fortune of 10 crores in Goa. A hilarious non-stop chase ensues against Police Inspector Kabir Nayak.',
      cast: 'Sanjay Dutt, Riteish Deshmukh, Arshad Warsi, Aashish Chaudhary, Jaaved Jaaferi',
      director: 'Indra Kumar (Shemaroo Comedy)',
      ageRating: 'U',
      releaseYear: '2007',
      durationOrSeasons: '2h 16m',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=1200&q=80',
      providerName: 'Shemaroo Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'LKNHVDPKy7g',
    ),
    EntertainmentTitle(
      id: 'movie_welcome',
      title: 'Welcome (वेलकम)',
      hindiTitle: 'वेलकम - मजनू भाई व उदय शेट्टी',
      category: 'movies',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: 'Miracle! Miracle! Comedy Blockbuster',
      description: 'Two underworld mafia bosses Uday and Majnu want their innocent sister married to a good gentleman. Chaos explodes when she falls for Rajiv, whose uncle refuses any alliance with criminals.',
      cast: 'Akshay Kumar, Nana Patekar, Anil Kapoor, Katrina Kaif, Paresh Rawal, Mallika Sherawat',
      director: 'Anees Bazmee (Shemaroo Movies)',
      ageRating: 'U/A 13+',
      releaseYear: '2007',
      durationOrSeasons: '2h 39m',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1578849278619-e73505e9610f?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1578849278619-e73505e9610f?w=1200&q=80',
      providerName: 'Shemaroo Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'AKiynoClCaA',
    ),
    EntertainmentTitle(
      id: 'movie_chup_chup_ke',
      title: 'Chup Chup Ke (चुप चुप के)',
      hindiTitle: 'चुप चुप के - जीतू व गुंड्या भाई',
      category: 'movies',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: 'Superhit Comedy of Errors',
      description: 'Drowning under unpaid debts, a boy fakes his own death but is rescued by Gujarati fishermen who mistake him for deaf and mute, pawn him off to a wealthy household.',
      cast: 'Shahid Kapoor, Kareena Kapoor, Paresh Rawal, Rajpal Yadav, Suniel Shetty, Om Puri',
      director: 'Priyadarshan',
      ageRating: 'U',
      releaseYear: '2006',
      durationOrSeasons: '2h 44m',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?w=1200&q=80',
      providerName: 'YouTube Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: '5t6D0lXIVjY',
    ),

    // ----------------------------------------------------
    // 3. OTT DISCOVERY (Official Deep Links to Netflix, Hotstar, Prime)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'ott_stranger_things',
      title: 'Stranger Things (स्ट्रेंजर थिंग्स)',
      hindiTitle: 'स्ट्रेंजर थिंग्स - नेटफ्लिक्स ओरिजिनल्स',
      category: 'ott',
      categoryLabel: 'OTT Discovery',
      language: 'English',
      tagline: 'Watch on Netflix Official',
      description: 'When a young boy vanishes, a small town uncovers a mystery involving secret experiments, terrifying supernatural forces and one strange little girl.',
      cast: 'Millie Bobby Brown, Finn Wolfhard, Winona Ryder, David Harbour',
      director: 'The Duffer Brothers',
      ageRating: 'U/A 16+',
      releaseYear: '2024',
      durationOrSeasons: '4 Seasons',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=1200&q=80',
      providerName: 'Netflix',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.netflix.com/title/80057281',
      availabilityLabel: 'Watch on Netflix',
    ),
    EntertainmentTitle(
      id: 'ott_mirzapur',
      title: 'Mirzapur (मिर्ज़ापुर)',
      hindiTitle: 'मिर्ज़ापुर - प्राइम वीडियो ओरिजिनल्स',
      category: 'ott',
      categoryLabel: 'OTT Discovery',
      language: 'Hindi',
      tagline: 'Watch on Prime Video Official',
      description: 'The iron-fisted Akhandanand Tripathi is a millionaire carpet exporter and the mafia don of Mirzapur. His son Munna is an unworthy, power-hungry heir.',
      cast: 'Pankaj Tripathi, Ali Fazal, Shweta Tripathi, Rasika Dugal, Divyenndu',
      director: 'Karan Anshuman, Gurmmeet Singh',
      ageRating: 'A 18+',
      releaseYear: '2024',
      durationOrSeasons: '3 Seasons',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200&q=80',
      providerName: 'Prime Video',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.primevideo.com/detail/Mirzapur/0PDOKATHSN7DYANIIFMBKN66V5',
      availabilityLabel: 'Watch on Prime Video',
    ),
    EntertainmentTitle(
      id: 'ott_special_ops',
      title: 'Special OPS (स्पेशल ऑप्स)',
      hindiTitle: 'स्पेशल ऑप्स - जियोहॉटस्टार स्पेशल',
      category: 'ott',
      categoryLabel: 'OTT Discovery',
      language: 'Hindi',
      tagline: 'Watch on JioHotstar Official',
      description: 'Himmat Singh of Research and Analysis Wing draws similar patterns in terrorist attacks and is convinced a single mastermind is behind all the attacks.',
      cast: 'Kay Kay Menon, Karan Tacker, Gautami Kapoor, Vinay Pathak',
      director: 'Neeraj Pandey',
      ageRating: 'U/A 16+',
      releaseYear: '2023',
      durationOrSeasons: '2 Seasons',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=1200&q=80',
      providerName: 'JioHotstar',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.hotstar.com/in/shows/special-ops/1260022894',
      availabilityLabel: 'Watch on JioHotstar',
    ),
    EntertainmentTitle(
      id: 'ott_squid_game',
      title: 'Squid Game (स्क्विड गेम)',
      hindiTitle: 'स्क्विड गेम - कोरियन ड्रामा हिंदी डब',
      category: 'ott',
      categoryLabel: 'OTT Discovery',
      language: 'Korean',
      tagline: 'Watch on Netflix Official',
      description: 'Hundreds of cash-strapped players accept a strange invitation to compete in children\'s games. Inside, a tempting prize awaits with deadly high stakes.',
      cast: 'Lee Jung-jae, Park Hae-soo, Wi Ha-joon, Jung Ho-yeon',
      director: 'Hwang Dong-hyuk',
      ageRating: 'A 18+',
      releaseYear: '2024',
      durationOrSeasons: '2 Seasons',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=1200&q=80',
      providerName: 'Netflix',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.netflix.com/title/81040344',
      availabilityLabel: 'Watch on Netflix',
    ),
    EntertainmentTitle(
      id: 'ott_jawan',
      title: 'Jawan (जवान)',
      hindiTitle: 'जवान - शाहरुख खान ब्लॉकबस्टर',
      category: 'ott',
      categoryLabel: 'OTT Discovery',
      language: 'Hindi',
      tagline: 'Watch on Netflix Official',
      description: 'A high-octane action thriller outlining the emotional journey of a man who is set to rectify the wrongs in society driven by a personal vendetta.',
      cast: 'Shah Rukh Khan, Nayanthara, Vijay Sethupathi, Deepika Padukone',
      director: 'Atlee Kumar',
      ageRating: 'U/A 16+',
      releaseYear: '2023',
      durationOrSeasons: '2h 49m',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=1200&q=80',
      providerName: 'Netflix',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.netflix.com/title/81696236',
      availabilityLabel: 'Watch on Netflix',
    ),

    // ----------------------------------------------------
    // 4. LIVE TV (100% Real Verified CDN HLS Streams)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'live_aajtak',
      title: 'Aaj Tak HD Live (आज तक)',
      hindiTitle: 'आज तक एचडी 24x7 लाइव',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'सबसे तेज़ • देश का नंबर 1 न्यूज़ चैनल',
      description: '24x7 Non-stop live breaking news, prime time debates, national elections, and ground investigations direct from India Today group.',
      cast: 'Anjana Om Kashyap, Shweta Singh, Sudhir Chaudhary',
      director: 'India Today Group',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=1200&q=80',
      providerName: 'India Today',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://feeds.intoday.in/aajtak/api/aajtakhd/master.m3u8',
      isLive: true,
      viewerCount: '48.2K',
    ),
    EntertainmentTitle(
      id: 'live_dd_sports',
      title: 'DD Sports HD (डीडी स्पोर्ट्स)',
      hindiTitle: 'डीडी स्पोर्ट्स लाइव क्रिकेट व खेल',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'Official Sports Broadcaster of India',
      description: 'Live Cricket, Hockey, Badminton, Khelo India youth championships, and Olympics coverage powered by Prasar Bharati.',
      cast: 'Sports Experts & National Commentators',
      director: 'Doordarshan India',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=1200&q=80',
      providerName: 'Doordarshan',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://d3qs3d2rkhfqrt.cloudfront.net/out/v1/b17adfe543354fdd8d189b110617cddd/index.m3u8',
      isLive: true,
      viewerCount: '32.1K',
    ),
    EntertainmentTitle(
      id: 'live_sansad_1',
      title: 'Sansad TV 1 HD (संसद टीवी)',
      hindiTitle: 'संसद टीवी लोक सभा व राष्ट्र',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'Parliament & Public Policy Live',
      description: 'Official direct live broadcast of Indian Parliament Lok Sabha proceedings, bills, national debates, and governance discussions.',
      cast: 'Members of Parliament & National Policy Analysts',
      director: 'Parliament of India',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=1200&q=80',
      providerName: 'Parliament TV',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/fff8f20221d5456e8922e689d71dedc3/index.m3u8',
      isLive: true,
      viewerCount: '19.6K',
    ),
    EntertainmentTitle(
      id: 'live_sansad_2',
      title: 'Sansad TV 2 HD (संसद टीवी 2)',
      hindiTitle: 'संसद टीवी राज्य सभा लाइव',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'Rajya Sabha & National Governance Live',
      description: 'Official direct live broadcast of Indian Parliament Rajya Sabha proceedings, national policies, and constitutional debates.',
      cast: 'Members of Rajya Sabha & National Analysts',
      director: 'Parliament of India',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?w=1200&q=80',
      providerName: 'Parliament TV',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/218f9e64bdce42369500e93cff50572f/index.m3u8',
      isLive: true,
      viewerCount: '17.3K',
    ),
    EntertainmentTitle(
      id: 'live_news24',
      title: 'News 24 Live (न्यूज़ 24)',
      hindiTitle: 'न्यूज़ 24 राष्ट्रीय समाचार लाइव',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'राष्ट्र की आवाज़ 24x7',
      description: 'Direct live stream of News 24 India covering breaking headlines, political analysis, state bulletins, and prime-time discussions.',
      cast: 'Manak Gupta, Anuradha Prasad, Sandeep Chaudhary',
      director: 'B.A.G. Films & Media',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '720p HD',
      posterUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1495020689067-958852a7765e?w=1200&q=80',
      providerName: 'News 24',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://stream.ottlive.co.in/news24/index.m3u8',
      isLive: true,
      viewerCount: '14.8K',
    ),
    EntertainmentTitle(
      id: 'live_indiatv',
      title: 'India TV Live (इंडिया टीवी)',
      hindiTitle: 'इंडिया टीवी 24x7 लाइव',
      category: 'live_tv',
      categoryLabel: 'Live TV',
      language: 'Hindi',
      tagline: 'आप की अदालत व सुपरफास्ट बुलेटिन',
      description: 'Popular national news channel featuring Aap Ki Adalat, special investigations, and lightning-fast speed news updates.',
      cast: 'Rajat Sharma, Saurav Sharma',
      director: 'Independent News Service',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=1200&q=80',
      providerName: 'India TV',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://vg-indiatv-waves.vgcdn.net/vglive-sk-394591/playlist.m3u8',
      isLive: true,
      viewerCount: '27.4K',
    ),
    EntertainmentTitle(
      id: 'live_9xm',
      title: '9XM Live (9XM म्यूज़िक)',
      hindiTitle: '9XM 24x7 बॉलीवुड म्यूज़िक',
      category: 'live_tv',
      categoryLabel: 'Music TV',
      language: 'Hindi',
      tagline: 'Haq Se Bollywood Hits',
      description: '24x7 Non-stop Bollywood blockbuster music videos, chartbuster dance tracks, Bade-Chote comedy gags, and artist interviews.',
      cast: 'Bade-Chote, Bheekhaji, Top Bollywood Singers',
      director: '9X Media Pvt Ltd',
      ageRating: 'U',
      releaseYear: '24x7 LIVE',
      durationOrSeasons: 'Live Stream',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=1200&q=80',
      providerName: '9X Media',
      playbackType: PlaybackType.hlsNative,
      availabilityLabel: 'Watch Free (Live)',
      streamUrl: 'https://wiselp.wiseplayout.com/9XM/master.m3u8',
      isLive: true,
      viewerCount: '38.5K',
    ),

    // ----------------------------------------------------
    // 5. KIDS (Official Free Cartoons)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'kids_chhota_bheem',
      title: 'Chhota Bheem (छोटा भीम)',
      hindiTitle: 'छोटा भीम - ढोलकपुर का वीर',
      category: 'kids',
      categoryLabel: 'Kids',
      language: 'Hindi',
      tagline: 'Official Green Gold Kids Entertainment',
      description: 'Follow the brave, energetic boy Chhota Bheem and his friends Chutki, Raju, and Jaggu as they protect the kingdom of Dholakpur from villains.',
      cast: 'Bheem, Chutki, Raju, Jaggu, Kalia, Dholu-Bholu',
      director: 'Rajiv Chilaka (Green Gold Animation)',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '12m Episodes',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1566438480900-0609be27a4be?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1566438480900-0609be27a4be?w=1200&q=80',
      providerName: 'Green Gold TV Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'Pv99CfX3Rxg',
    ),
    EntertainmentTitle(
      id: 'kids_motu_patlu',
      title: 'Motu Patlu (मोटू पतलू)',
      hindiTitle: 'मोटू पतलू - फुरफुरी नगर की कॉमेडी',
      category: 'kids',
      categoryLabel: 'Kids',
      language: 'Hindi',
      tagline: 'Official Wow Kidz Animation',
      description: 'Two best friends living in Furfuri Nagar land in funny trouble every day, getting rescued by Motu\'s super strength fueled by samosas.',
      cast: 'Motu, Patlu, Dr. Jhatka, Ghasitaram, John the Don',
      director: 'Suhas Kadav (Wow Kidz)',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '15m Episodes',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=1200&q=80',
      providerName: 'Wow Kidz Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'zkNNSvQknXM',
    ),

    // ----------------------------------------------------
    // 6. DOCUMENTARY (Discovery & Knowledge)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'doc_sinauli',
      title: 'Secrets of Sinauli (सिनौली के रहस्य)',
      hindiTitle: 'सिनौली के रहस्य - डिस्कवरी इंडिया',
      category: 'documentary',
      categoryLabel: 'Documentary',
      language: 'Hindi',
      tagline: 'Archaeological Discovery of the Century',
      description: 'Manoj Bajpayee and archeologist Dr. Sanjay Manjul investigate the sensational excavation of 4000-year-old warrior chariots and copper shields in Sinauli, UP.',
      cast: 'Manoj Bajpayee, Dr. Sanjay Manjul',
      director: 'Neeraj Pandey (discovery+)',
      ageRating: 'U',
      releaseYear: '2022',
      durationOrSeasons: '55m Feature',
      quality: '1080p HD',
      posterUrl: 'https://images.unsplash.com/photo-1461360370896-922624d12aa1?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1461360370896-922624d12aa1?w=1200&q=80',
      providerName: 'discovery+ Free',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      youtubeId: 'JWR0bf2Opm0',
    ),
    EntertainmentTitle(
      id: 'doc_our_planet',
      title: 'Our Planet (आवर प्लैनेट)',
      hindiTitle: 'आवर प्लैनेट - नेटफ्लिक्स डॉक्यूमेंट्री',
      category: 'documentary',
      categoryLabel: 'Documentary',
      language: 'English',
      tagline: 'Watch on Netflix Official',
      description: 'Experience our planet\'s natural beauty and examine how climate change impacts all living creatures in this ambitious documentary of spectacular scope.',
      cast: 'David Attenborough',
      director: 'Alastair Fothergill',
      ageRating: 'U',
      releaseYear: '2023',
      durationOrSeasons: '8 Episodes',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=1200&q=80',
      providerName: 'Netflix',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.netflix.com/title/80049832',
      availabilityLabel: 'Watch on Netflix',
    ),

    // ----------------------------------------------------
    // 7. ANIME (Crunchyroll & Netflix Discovery)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'anime_demon_slayer',
      title: 'Demon Slayer: Kimetsu no Yaiba',
      hindiTitle: 'डेमन स्लेयर - किमेत्सु नो याइबा (हिंदी डब)',
      category: 'anime',
      categoryLabel: 'Anime',
      language: 'Japanese',
      tagline: 'Watch on Netflix / Crunchyroll',
      description: 'After a demon attack leaves his family slain and his sister cursed, Tanjiro Kamado embarks upon a perilous journey to find a cure and avenge his family.',
      cast: 'Natsuki Hanae, Akari Kito, Hiro Shimono',
      director: 'Haruo Sotozaki (ufotable)',
      ageRating: 'U/A 16+',
      releaseYear: '2024',
      durationOrSeasons: '4 Seasons',
      quality: '4K Ultra HD',
      posterUrl: 'https://images.unsplash.com/photo-1578632767115-351597cf2477?w=600&q=80',
      bannerUrl: 'https://images.unsplash.com/photo-1578632767115-351597cf2477?w=1200&q=80',
      providerName: 'Netflix',
      playbackType: PlaybackType.providerLink,
      officialUrl: 'https://www.netflix.com/title/81091393',
      availabilityLabel: 'Watch on Netflix',
    ),
  ];

  List<EntertainmentTitle> get _filteredTitles {
    final query = _searchQuery.trim().toLowerCase();
    return _catalog.where((item) {
      // Category filter (ENT-02)
      if (_activeCategory != 'all' && item.category != _activeCategory) {
        return false;
      }
      // Language filter (ENT-03)
      if (_activeLanguage != 'all' && item.language.toLowerCase() != _activeLanguage.toLowerCase()) {
        return false;
      }
      // Search text filter (ENT-03)
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.hindiTitle.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.cast.toLowerCase().contains(query) ||
          item.director.toLowerCase().contains(query) ||
          item.providerName.toLowerCase().contains(query) ||
          item.categoryLabel.toLowerCase().contains(query);
    }).toList();
  }

  void _openTitleDetails(EntertainmentTitle title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _buildNetflixDetailsSheet(title),
    );
  }

  void _playTitle(EntertainmentTitle title, {EntertainmentEpisode? episode}) async {
    _addToHistory(title.id);

    // 1. Premium title: open official provider app/site via deep link (BRD ENT-05)
    if (title.playbackType == PlaybackType.providerLink) {
      final url = title.officialUrl ?? '';
      if (url.isNotEmpty) {
        try {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            return;
          }
        } catch (_) {}
      }
    }

    // 2. Free title: open in-app player (YouTube embed / native HLS)
    final ytId = episode?.youtubeId ?? title.youtubeId;
    final stream = episode?.streamUrl ?? title.streamUrl;
    final playTitle = episode != null ? '${title.title} - ${episode.title}' : title.title;

    OttPlayerScreen.playMedia(
      context,
      title: playTitle,
      subtitle: episode != null ? episode.description : title.tagline,
      youtubeId: ytId,
      streamUrl: stream,
      category: title.categoryLabel,
      quality: title.quality,
    );
  }

  void _playShortDrama(ShortDramaSeries series, [int episodeIdx = 0]) {
    _addToHistory('drama_${series.id}');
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final lang = LanguageService();
        final featured = _catalog.firstWhere((t) => t.id == 'series_aspirants', orElse: () => _catalog.first);
        final top10Titles = _catalog.take(10).toList();
        final moviesList = _catalog.where((t) => t.category == 'movies').toList();
        final ottList = _catalog.where((t) => t.category == 'ott').toList();
        final tvShowsList = _catalog.where((t) => t.category == 'tv_shows').toList();
        final liveTvList = _catalog.where((t) => t.category == 'live_tv').toList();
        final animeList = _catalog.where((t) => t.category == 'anime').toList();
        final kidsList = _catalog.where((t) => t.category == 'kids').toList();
        final docList = _catalog.where((t) => t.category == 'documentary').toList();
        final shortDramas = OpenOttResolverService.viralShortDramas;

        // History titles
        final historyTitles = _history
            .map((id) => _catalog.cast<EntertainmentTitle?>().firstWhere((t) => t?.id == id, orElse: () => null))
            .whereType<EntertainmentTitle>()
            .toList();

        // Watchlist titles
        final watchlistTitles = _myList
            .map((id) => _catalog.cast<EntertainmentTitle?>().firstWhere((t) => t?.id == id, orElse: () => null))
            .whereType<EntertainmentTitle>()
            .toList();

        return Scaffold(
          backgroundColor: const Color(0xFF070B14), // Dark Navy Theme
          body: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Header with Clapperboard Logo, Search Bar, Categories & Language Filters
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Logo & Search Box
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)], // Purple & Cyan gradient
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00E5FF).withOpacity(0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.movie_creation_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    'MSIXA',
                                    style: GoogleFonts.syne(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                lang.isHindi ? 'मनोरंजन हब' : 'ENTERTAINMENT',
                                style: GoogleFonts.outfit(
                                  color: const Color(0xFF00E5FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Search Text Field
                            Container(
                              width: 165,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (val) => setState(() => _searchQuery = val),
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: lang.isHindi ? 'खोजें...' : 'Search...',
                                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.white60, size: 16),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? GestureDetector(
                                          onTap: () {
                                            _searchController.clear();
                                            setState(() => _searchQuery = '');
                                          },
                                          child: const Icon(Icons.close, color: Colors.white70, size: 14),
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Row 2: Category Chips (BRD ENT-02)
                        SizedBox(
                          height: 34,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildCategoryChip('all', lang.isHindi ? '🌟 सभी' : '🌟 All'),
                              _buildCategoryChip('movies', lang.isHindi ? '🎬 फिल्में' : '🎬 Movies'),
                              _buildCategoryChip('ott', lang.isHindi ? '🍿 ओटीटी' : '🍿 OTT'),
                              _buildCategoryChip('short_dramas', lang.isHindi ? '📱 शॉर्ट ड्रामा' : '📱 Short Dramas'),
                              _buildCategoryChip('tv_shows', lang.isHindi ? '📺 वेब शो' : '📺 TV Shows'),
                              _buildCategoryChip('live_tv', lang.isHindi ? '🔴 लाइव टीवी' : '🔴 Live TV'),
                              _buildCategoryChip('anime', lang.isHindi ? '⚡ एनिमे' : '⚡ Anime'),
                              _buildCategoryChip('kids', lang.isHindi ? '🧸 किड्स' : '🧸 Kids'),
                              _buildCategoryChip('documentary', lang.isHindi ? '🌍 डॉक्यूमेंट्री' : '🌍 Documentary'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Row 3: Language Filter Pills (BRD ENT-03)
                        SizedBox(
                          height: 26,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildLanguagePill('all', 'All Languages'),
                              _buildLanguagePill('Hindi', 'हिंदी'),
                              _buildLanguagePill('English', 'English'),
                              _buildLanguagePill('Tamil', 'தமிழ்'),
                              _buildLanguagePill('Telugu', 'తెలుగు'),
                              _buildLanguagePill('Punjabi', 'ਪੰਜਾਬੀ'),
                              _buildLanguagePill('Korean', '한국어'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Search Filter Mode
              if (_searchQuery.isNotEmpty || _activeCategory != 'all' || _activeLanguage != 'all') ...[
                if (_activeCategory == 'short_dramas') ...[
                  // Dedicated Short Dramas Grid
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.64,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 14,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final drama = shortDramas[index % shortDramas.length];
                          return _buildShortDramaCard(drama, lang);
                        },
                        childCount: shortDramas.length,
                      ),
                    ),
                  ),
                ] else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    sliver: _filteredTitles.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 80),
                              child: Center(
                                child: Column(
                                  children: [
                                    const Icon(Icons.search_off_rounded, size: 48, color: Colors.white38),
                                    const SizedBox(height: 12),
                                    Text(
                                      lang.isHindi ? 'कोई शो या मूवी नहीं मिली' : 'No titles found matching criteria',
                                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                                    ),
                                    const SizedBox(height: 14),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF00E5FF).withOpacity(0.2),
                                        foregroundColor: const Color(0xFF00E5FF),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _searchQuery = '';
                                          _activeCategory = 'all';
                                          _activeLanguage = 'all';
                                          _searchController.clear();
                                        });
                                      },
                                      icon: const Icon(Icons.refresh_rounded, size: 16),
                                      label: const Text('Reset Filters'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.62,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 12,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final title = _filteredTitles[index];
                                return _buildVerticalPosterCard(title, lang);
                              },
                              childCount: _filteredTitles.length,
                            ),
                          ),
                  ),
                ],
              ] else ...[
                // ==========================================
                // NETFLIX & HOTSTAR STANDARD MASTER HUB VIEW
                // ==========================================

                // 2. Netflix-Style Hero Billboard (Featured Spotlight Showcase)
                SliverToBoxAdapter(
                  child: _buildNetflixHeroBillboard(featured, lang),
                ),

                // 3. Continue Watching (History) Row (BRD ENT-07)
                if (historyTitles.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: lang.isHindi ? '⏱️ जारी रखें • Continue Watching' : '⏱️ Continue Watching',
                    actionLabel: lang.isHindi ? 'साफ़ करें' : 'Clear',
                    onAction: _clearHistory,
                  ),
                  _buildHorizontalPosterRow(historyTitles, lang),
                ],

                // 4. My Watchlist Row (BRD ENT-07)
                if (watchlistTitles.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: lang.isHindi ? '📌 मेरी वॉचलिस्ट • My Watchlist' : '📌 My Watchlist',
                  ),
                  _buildHorizontalPosterRow(watchlistTitles, lang),
                ],

                // 5. Signature Netflix "TOP 10 IN INDIA TODAY" Row
                _buildSectionTitle(
                  title: lang.isHindi ? '🏆 टॉप 10 भारत में आज • Top 10 Today' : '🏆 Top 10 in India Today',
                ),
                _buildNetflixTop10Row(top10Titles, lang),

                // 6. VIRAL SHORT DRAMAS ROW (ReelShort / DramaBox Spotlight)
                _buildSectionTitle(
                  title: lang.isHindi ? '📱 शॉर्ट ड्रामा (ReelShort & ShortMax)' : '📱 Viral Short Dramas',
                  actionLabel: 'See All >',
                  onAction: () => setState(() => _activeCategory = 'short_dramas'),
                ),
                _buildShortDramasRow(shortDramas, lang),

                // 7. Binge-Worthy Indian Web Series (TV Shows)
                _buildSectionTitle(
                  title: lang.isHindi ? '🍿 लोकप्रिय वेब सीरीज़ व ड्रामा' : '🍿 Binge-Worthy Web Series',
                ),
                _buildHorizontalPosterRow(tvShowsList, lang),

                // 8. 24x7 Live TV Channels (Real Verified Streams)
                _buildSectionTitle(
                  title: lang.isHindi ? '🔴 24x7 लाइव टीवी व राष्ट्रीय समाचार' : '🔴 24x7 Live TV & News',
                ),
                _buildHorizontalLiveTvRow(liveTvList, lang),

                // 9. Blockbuster Indian Cinema & Full Movies
                _buildSectionTitle(
                  title: lang.isHindi ? '🎬 सुपरहिट सिनेमा व ऑल-टाइम ब्लॉकबस्टर' : '🎬 Blockbuster Cinema & Movies',
                ),
                _buildHorizontalPosterRow(moviesList, lang),

                // 10. OTT Discovery (Netflix, Hotstar, Prime Video Official)
                _buildSectionTitle(
                  title: lang.isHindi ? '🌟 ओटीटी डिस्कवरी (Netflix, Hotstar, Prime)' : '🌟 OTT Discovery & Shows',
                ),
                _buildHorizontalPosterRow(ottList, lang),

                // 11. Kids Entertainment (Chhota Bheem, Motu Patlu)
                if (kidsList.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: lang.isHindi ? '🧸 किड्स स्पेशल • Cartoons & Animation' : '🧸 Kids Cartoons & Fun',
                  ),
                  _buildHorizontalPosterRow(kidsList, lang),
                ],

                // 12. Anime & Animation (Naruto, Demon Slayer)
                if (animeList.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: lang.isHindi ? '⚡ एनिमे व जापानी ड्रामा' : '⚡ Popular Anime Hits',
                  ),
                  _buildHorizontalPosterRow(animeList, lang),
                ],

                // 13. Documentaries & Discovery
                if (docList.isNotEmpty) ...[
                  _buildSectionTitle(
                    title: lang.isHindi ? '🌍 डॉक्यूमेंट्री व ज्ञान' : '🌍 Documentaries & Science',
                  ),
                  _buildHorizontalPosterRow(docList, lang),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(String key, String label) {
    final isSelected = _activeCategory == key;
    return GestureDetector(
      onTap: () => setState(() => _activeCategory = key),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white70,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguagePill(String key, String label) {
    final isSelected = _activeLanguage.toLowerCase() == key.toLowerCase();
    return GestureDetector(
      onTap: () => setState(() => _activeLanguage = key),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C4DFF).withOpacity(0.3) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF7C4DFF) : Colors.white10,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white60,
            fontSize: 9.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle({required String title, String? actionLabel, VoidCallback? onAction}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (actionLabel != null && onAction != null)
              GestureDetector(
                onTap: onAction,
                child: Text(
                  actionLabel,
                  style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SHORT DRAMA CARD (DramaBox / ReelShort Format)
  // ==========================================
  Widget _buildShortDramaCard(ShortDramaSeries drama, LanguageService lang) {
    return GestureDetector(
      onTap: () => _playShortDrama(drama),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101726),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: drama.posterUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                      errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: drama.isFullStory ? const Color(0xFF059669) : const Color(0xFFD97706),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          drama.availabilityLabel.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.remove_red_eye_rounded, color: Colors.white70, size: 10),
                            const SizedBox(width: 3),
                            Text(
                              drama.views,
                              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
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
                    drama.title,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        drama.genre,
                        style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        drama.totalEpisodes,
                        style: const TextStyle(color: Colors.white54, fontSize: 10),
                      ),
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

  // ==========================================
  // SHORT DRAMAS ROW (ReelShort / DramaBox Carousel)
  // ==========================================
  Widget _buildShortDramasRow(List<ShortDramaSeries> list, LanguageService lang) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 235,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final drama = list[index];
            return Container(
              width: 135,
              margin: const EdgeInsets.only(right: 12),
              child: _buildShortDramaCard(drama, lang),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // NETFLIX-STYLE HERO BILLBOARD
  // ==========================================
  Widget _buildNetflixHeroBillboard(EntertainmentTitle featured, LanguageService lang) {
    final isInList = _myList.contains(featured.id);
    return Container(
      height: 380,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Banner Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: featured.bannerUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: const Color(0xFF101726)),
              errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
            ),
          ),

          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.95),
                ],
                stops: const [0.3, 0.65, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Content Overlays
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Tagline Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C4DFF).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    featured.tagline.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 6),

                // Title
                Text(
                  featured.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),

                // Tags
                Text(
                  '${featured.categoryLabel} • ${featured.quality} • ${featured.releaseYear} • ${featured.language}',
                  style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Play Button
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 24),
                      label: Text(
                        featured.playbackType == PlaybackType.providerLink
                            ? 'Watch on ${featured.providerName}'
                            : 'Watch Free',
                        style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => _playTitle(featured),
                    ),
                    const SizedBox(width: 10),

                    // My List Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      icon: Icon(
                        isInList ? Icons.check_rounded : Icons.add_rounded,
                        color: isInList ? const Color(0xFF00E5FF) : Colors.white,
                        size: 20,
                      ),
                      label: Text(
                        isInList ? 'In List' : 'My List',
                        style: TextStyle(
                          color: isInList ? const Color(0xFF00E5FF) : Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () => _toggleMyList(featured.id),
                    ),
                    const SizedBox(width: 8),

                    // Info Button
                    IconButton(
                      icon: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 22),
                      onPressed: () => _openTitleDetails(featured),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SIGNATURE NETFLIX "TOP 10" ROW WITH METALLIC NUMBERS
  // ==========================================
  Widget _buildNetflixTop10Row(List<EntertainmentTitle> titles, LanguageService lang) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 190,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: titles.length,
          itemBuilder: (context, index) {
            final title = titles[index];
            final rank = index + 1;
            return GestureDetector(
              onTap: () => _openTitleDetails(title),
              child: Container(
                width: 140,
                margin: const EdgeInsets.only(right: 12),
                child: Stack(
                  children: [
                    // Giant Rank Number
                    Positioned(
                      left: -4,
                      bottom: -10,
                      child: Text(
                        '$rank',
                        style: GoogleFonts.syne(
                          fontSize: 100,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF162035),
                          shadows: [
                            const Shadow(
                              color: Color(0xFF00E5FF),
                              blurRadius: 1.5,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Poster
                    Positioned(
                      left: 36,
                      top: 0,
                      bottom: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: title.posterUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                              errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
                            ),
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C4DFF),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: const Text(
                                  'TOP 10',
                                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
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
          },
        ),
      ),
    );
  }

  // ==========================================
  // HORIZONTAL POSTER ROWS (2:3 Cinema Ratio)
  // ==========================================
  Widget _buildHorizontalPosterRow(List<EntertainmentTitle> titles, LanguageService lang) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 185,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: titles.length,
          itemBuilder: (context, index) {
            final title = titles[index];
            return GestureDetector(
              onTap: () => _openTitleDetails(title),
              child: Container(
                width: 115,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: title.posterUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                        errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
                      ),
                      // Provider or Quality Badge
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: _getProviderColor(title.providerName),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            title.providerName.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Text(
                            title.title,
                            style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // HORIZONTAL LIVE TV ROW (16:9 Broadcast Ratio)
  // ==========================================
  Widget _buildHorizontalLiveTvRow(List<EntertainmentTitle> channels, LanguageService lang) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 145,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final ch = channels[index];
            return GestureDetector(
              onTap: () => _playTitle(ch),
              child: Container(
                width: 210,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                  color: const Color(0xFF101726),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: ch.bannerUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                        errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.fiber_manual_record_rounded, color: Colors.white, size: 8),
                              SizedBox(width: 3),
                              Text(
                                'LIVE',
                                style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 8,
                        left: 8,
                        right: 8,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ch.title,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${ch.viewerCount} watching',
                              style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // VERTICAL POSTER CARD (Grid View for Search/Category)
  // ==========================================
  Widget _buildVerticalPosterCard(EntertainmentTitle title, LanguageService lang) {
    return GestureDetector(
      onTap: () => _openTitleDetails(title),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
          color: const Color(0xFF101726),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: title.posterUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                errorWidget: (_, __, ___) => Container(color: const Color(0xFF101726)),
              ),
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: _getProviderColor(title.providerName),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    title.providerName.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 6.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    title.title,
                    style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // NETFLIX / HOTSTAR TITLE DETAILS MODAL SHEET
  // (Full BRD ENT-04 & ENT-05 Implementation)
  // ==========================================
  Widget _buildNetflixDetailsSheet(EntertainmentTitle title) {
    final isInList = _myList.contains(title.id);
    return StatefulBuilder(
      builder: (context, setSheetState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.88,
          decoration: const BoxDecoration(
            color: Color(0xFF0F1523),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 4),
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Backdrop Banner
                      Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: title.bannerUrl,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          Positioned.fill(
                            child: Center(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  _playTitle(title);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.65),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title.title,
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Meta Row
                            Row(
                              children: [
                                Text(
                                  title.releaseYear,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: Colors.white12,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Text(
                                    title.ageRating,
                                    style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  title.durationOrSeasons,
                                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C4DFF).withOpacity(0.25),
                                    border: Border.all(color: const Color(0xFF7C4DFF), width: 0.8),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Text(
                                    title.quality,
                                    style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Spacer(),
                                // Provider Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getProviderColor(title.providerName),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    title.providerName.toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Main Action Button (BRD ENT-05)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: title.playbackType == PlaybackType.providerLink
                                      ? _getProviderColor(title.providerName)
                                      : Colors.white,
                                  foregroundColor: title.playbackType == PlaybackType.providerLink
                                      ? Colors.white
                                      : Colors.black,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                                icon: Icon(
                                  title.playbackType == PlaybackType.providerLink
                                      ? Icons.open_in_new_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 22,
                                ),
                                label: Text(
                                  title.availabilityLabel,
                                  style: TextStyle(
                                    color: title.playbackType == PlaybackType.providerLink ? Colors.white : Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _playTitle(title);
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Synopsis
                            Text(
                              title.description,
                              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.4),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Starring: ${title.cast}',
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Creator / Director: ${title.director}',
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                            const SizedBox(height: 16),

                            // Action Bar (My List, Share)
                            Row(
                              children: [
                                Column(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        isInList ? Icons.check_rounded : Icons.add_rounded,
                                        color: isInList ? const Color(0xFF00E5FF) : Colors.white,
                                      ),
                                      onPressed: () {
                                        _toggleMyList(title.id);
                                        setSheetState(() {});
                                      },
                                    ),
                                    Text(
                                      isInList ? 'In List' : 'My List',
                                      style: TextStyle(
                                        color: isInList ? const Color(0xFF00E5FF) : Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 28),
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Sharing ${title.title}')),
                                        );
                                      },
                                    ),
                                    const Text('Share', style: TextStyle(color: Colors.white70, fontSize: 10)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Episodes List (For Multi-Episode Web Series)
                            if (title.episodes != null && title.episodes!.isNotEmpty) ...[
                              const Divider(color: Colors.white12),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Episodes (${title.episodes!.length})',
                                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    title.durationOrSeasons,
                                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: title.episodes!.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (context, idx) {
                                  final ep = title.episodes![idx];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.pop(context);
                                      _playTitle(title, episode: ep);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.04),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.white10),
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                CachedNetworkImage(
                                                  imageUrl: ep.thumbnailUrl,
                                                  width: 100,
                                                  height: 60,
                                                  fit: BoxFit.cover,
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.all(6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withOpacity(0.6),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  ep.title,
                                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  ep.duration,
                                                  style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  ep.description,
                                                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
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
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getProviderColor(String provider) {
    final p = provider.toLowerCase();
    if (p.contains('netflix')) return const Color(0xFFE50914);
    if (p.contains('hotstar')) return const Color(0xFF0C20D6);
    if (p.contains('prime')) return const Color(0xFF00A8E1);
    if (p.contains('zee5')) return const Color(0xFF8230C6);
    if (p.contains('jiocinema')) return const Color(0xFFD80065);
    if (p.contains('shortmax') || p.contains('reelshort') || p.contains('dramabox')) {
      return const Color(0xFF7C4DFF);
    }
    return const Color(0xFF00E5FF);
  }
}
