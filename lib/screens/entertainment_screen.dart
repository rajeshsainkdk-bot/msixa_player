import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/player_provider.dart';
import '../services/language_service.dart';
import '../services/open_ott_resolver_service.dart';
import 'ott_player_screen.dart';
import 'short_dramas_screen.dart';
import 'profile_screen.dart';

/// Playback Type for In-App Playback
enum PlaybackType {
  freeEmbed,    // Verified in-app embed / video player
  hlsNative,    // Verified native ExoPlayer stream (Live TV)
}

/// Episode Model for Multi-Episode Web Series & Shows
class EntertainmentEpisode {
  final int episodeNumber;
  final String title;
  final String hindiTitle;
  final String duration;
  final String description;
  final String thumbnailUrl;
  final String? videoId;
  final String? streamUrl;

  const EntertainmentEpisode({
    required this.episodeNumber,
    required this.title,
    required this.hindiTitle,
    required this.duration,
    required this.description,
    required this.thumbnailUrl,
    this.videoId,
    this.streamUrl,
  });
}

/// Master Entertainment Title Model (100% MSIXA In-App Playback)
class EntertainmentTitle {
  final String id;
  final String title;
  final String hindiTitle;
  final String category; // 'movies', 'ott', 'tv_shows', 'live_tv', 'anime', 'kids', 'dramas'
  final String subCategory; // 'all', 'action', 'south_dubbed', 'comedy', 'romance', 'thriller', 'serials', etc.
  final String categoryLabel;
  final String language; // 'Hindi'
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
  final String providerName; // 'MSIXA Original', 'MSIXA Cinema', 'MSIXA Stream'
  final PlaybackType playbackType;
  final String availabilityLabel; // 'Watch Now', 'Watch Free', 'MSIXA Stream'
  final String? videoId;
  final String? streamUrl;
  final bool isLive;
  final String viewerCount;
  final List<EntertainmentEpisode>? episodes;

  const EntertainmentTitle({
    required this.id,
    required this.title,
    required this.hindiTitle,
    required this.category,
    this.subCategory = 'all',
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
    this.providerName = 'MSIXA Stream',
    this.playbackType = PlaybackType.freeEmbed,
    this.availabilityLabel = 'Watch Now',
    this.videoId,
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
  String _selectedCategory = 'all'; // 'all', 'movies', 'ott', 'dramas', 'live_tv', 'tv_shows', 'anime', 'kids'
  String _selectedMovieSubCategory = 'all'; // 'all', 'action', 'south_dubbed', 'comedy', 'romance', 'thriller'
  String _selectedLiveSubCategory = 'all'; // 'all', 'movies', 'serials', 'music', 'news'
  String _selectedLanguage = 'All'; // 'All', 'Hindi'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  // Local Storage for Continue Watching & Watchlist
  List<String> _history = [];
  List<String> _watchlist = [];

  @override
  void initState() {
    super.initState();
    _loadStoredPreferences();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStoredPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _history = prefs.getStringList('msixa_ent_history') ?? [];
      _watchlist = prefs.getStringList('msixa_ent_watchlist') ?? [];
    });
  }

  Future<void> _addToHistory(String titleId) async {
    final prefs = await SharedPreferences.getInstance();
    _history.remove(titleId);
    _history.insert(0, titleId);
    if (_history.length > 20) _history = _history.sublist(0, 20);
    await prefs.setStringList('msixa_ent_history', _history);
    setState(() {});
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('msixa_ent_history');
    setState(() {
      _history = [];
    });
  }

  Future<void> _toggleWatchlist(String titleId) async {
    final prefs = await SharedPreferences.getInstance();
    if (_watchlist.contains(titleId)) {
      _watchlist.remove(titleId);
    } else {
      _watchlist.add(titleId);
    }
    await prefs.setStringList('msixa_ent_watchlist', _watchlist);
    setState(() {});
  }

  // ==========================================
  // MASTER VERIFIED CURATED ENTERTAINMENT CATALOG
  // 100% In-App Playback - Zero Third-Party Branding
  // ==========================================
  static const List<EntertainmentTitle> _catalog = [
    // ----------------------------------------------------
    // 1. FEATURED DRAMAS & SHOWS (100% In-App Playback)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'drama_tere_bin',
      title: 'Tere Bin (Trending Drama)',
      hindiTitle: 'तेरे बिन - भावुक प्रेम कहानी',
      category: 'dramas',
      subCategory: 'romance',
      categoryLabel: 'रोमांटिक ड्रामा',
      language: 'Hindi',
      tagline: 'Romance • Drama • Family',
      description: 'A clash of immense ego, intense passion, and unbreakable family ties that captures hearts worldwide.',
      cast: 'Wahaj Ali, Yumna Zaidi, Bushra Ansari',
      director: 'Siraj-ul-Haque',
      ageRating: 'U/A 13+',
      releaseYear: '2023',
      durationOrSeasons: 'Season 1 • 58 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Now',
      videoId: '0Kl1ucZuSZ8',
    ),
    EntertainmentTitle(
      id: 'drama_mere_humsafar',
      title: 'Mere Humsafar (Emotional Series)',
      hindiTitle: 'मेरे हमसफ़र - हमसफ़र की तलाश',
      category: 'dramas',
      subCategory: 'romance',
      categoryLabel: 'पारिवारिक ड्रामा',
      language: 'Hindi',
      tagline: 'Heartfelt Family & Emotional Drama',
      description: 'Raised under severe hardship, an innocent girl finds unexpected protection, love, and dignity.',
      cast: 'Farhan Saeed, Hania Aamir, Saba Hameed',
      director: 'Qasim Ali Mureed',
      ageRating: 'U/A 13+',
      releaseYear: '2023',
      durationOrSeasons: 'Season 1 • 40 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Now',
      videoId: 'JWbnEt3xuos',
    ),

    // ----------------------------------------------------
    // 2. DAILY TV SHOWS & ICONIC SERIALS (Multi-Episode)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'show_tarak_mehta',
      title: 'Taarak Mehta Ka Ooltah Chashmah',
      hindiTitle: 'तारक मेहता का उल्टा चश्मा',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'डेली कॉमेडी शो',
      language: 'Hindi',
      tagline: 'हंसते रहो, मुस्कुराते रहो गोकुलधाम के साथ!',
      description: 'The residents of Gokuldham Society face comical everyday problems and overcome them with unity, wit, and cheerful communal harmony.',
      cast: 'Dilip Joshi, Disha Vakani, Shailesh Lodha, Amit Bhatt',
      director: 'Malav Rajda',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • लोकप्रिय एपिसोड',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JWbnEt3xuos',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Gokuldham Diwali Celebration',
          hindiTitle: 'एपिसोड 1: गोकुलधाम में दिवाली का जश्न',
          duration: '22m 10s',
          description: 'Gokuldham gears up for Diwali festivities as Jethalal faces unexpected delivery trouble with Sundarlal.',
          thumbnailUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
          videoId: 'JWbnEt3xuos',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Babita Ji Special Treat',
          hindiTitle: 'एपिसोड 2: बबीता जी की स्पेशल पार्टी व अय्यर का रिएक्शन',
          duration: '21m 45s',
          description: 'Babita invites society members for a celebration, leaving Jethalal excited and Champaklal observant.',
          thumbnailUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
          videoId: '0Kl1ucZuSZ8',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Bhide Society Meeting Resolution',
          hindiTitle: 'एपिसोड 3: भिड़े की सोसाइटी मीटिंग और मेंटेनेंस हंगामा',
          duration: '23m 15s',
          description: 'Ekmeva Secretary Bhide calls an urgent society meeting for maintenance dues and surprises all.',
          thumbnailUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
          videoId: 'TmxYlA26Jr4',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_cid',
      title: 'CID (सीआईडी - स्पेशल इन्वेस्टिगेशन)',
      hindiTitle: 'सीआईडी - दया दरवाज़ा तोड़ो!',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'क्राइम इन्वेस्टिगेशन',
      language: 'Hindi',
      tagline: 'कुछ तो गड़बड़ है दया... दरवाजा तोड़ो!',
      description: 'ACP Pradyuman, Senior Inspector Abhijeet, and Daya investigate high-profile criminal cases, solving baffling forensic mysteries.',
      cast: 'Shivaji Satam, Aditya Srivastava, Dayanand Shetty, Narendra Gupta',
      director: 'B. P. Singh',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • सुपरहिट केस',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Case 1: The Abandoned Warehouse Secret',
          hindiTitle: 'केस 1: बंद गोदाम का अनसुलझा राज़',
          duration: '42m 10s',
          description: 'A nighttime break-in leaves Dr. Salunkhe puzzled with rare forensic clues.',
          thumbnailUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
          videoId: '0Kl1ucZuSZ8',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Case 2: The Midnight Phone Call',
          hindiTitle: 'केस 2: आधी रात की अज्ञात कॉल',
          duration: '44m 30s',
          description: 'Abhijeet uncovers a counterfeit racket operating in the city outskirts.',
          thumbnailUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
          videoId: 'JWbnEt3xuos',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_crime_patrol',
      title: 'Crime Patrol Satark (क्राइम पेट्रोल सतर्क)',
      hindiTitle: 'क्राइम पेट्रोल सतर्क - सावधान रहिए',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'क्राइम व समाज',
      language: 'Hindi',
      tagline: 'सच्ची घटनाओं पर आधारित इन्वेस्टिगेशन',
      description: 'Anup Soni narrates real-life crime cases from across India, presenting psychological roots of crime and the relentless pursuit of justice by law enforcement.',
      cast: 'Anup Soni and Real-Life Enactors',
      director: 'Subramanian S. Iyer',
      ageRating: 'U/A 16+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • सच्ची घटनाएं',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'TmxYlA26Jr4',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Vanishing Heir',
          hindiTitle: 'एपिसोड 1: लापता उत्तराधिकारी की खोज',
          duration: '43m 15s',
          description: 'A wealthy family reports their only son missing under mysterious financial debts.',
          thumbnailUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
          videoId: 'TmxYlA26Jr4',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_bhabhi_ji',
      title: 'Bhabhi Ji Ghar Par Hain (भाभी जी घर पर हैं)',
      hindiTitle: 'भाभी जी घर पर हैं - हंसी का तड़का',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'कॉमेडी धारावाहिक',
      language: 'Hindi',
      tagline: 'सही पकड़े हैं! कानपुर की अनोखी हंसी',
      description: 'Two neighboring Kanpur couples, Manmohan Tiwari & Angoori and Vibhuti Narayan & Anita, engage in harmless flirtations and chaotic domestic antics.',
      cast: 'Aasif Sheikh, Rohitashv Gour, Shubhangi Atre, Vidisha Srivastava',
      director: 'Shashank Bali',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • लोकप्रिय एपिसोड',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'AKiynoClCaA',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Vibhuti Narayan London Business',
          hindiTitle: 'एपिसोड 1: विभूति का नया लंदन बिजनेस प्लान',
          duration: '22m 05s',
          description: 'Vibhuti decides to impress Angoori Bhabhi by launching an export-import trade company.',
          thumbnailUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
          videoId: 'AKiynoClCaA',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_ramayan',
      title: 'Ramayan (रामायण - संपूर्ण महागाथा)',
      hindiTitle: 'रामायण - रामानंद सागर की अमर गाथा',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'पौराणिक महागाथा',
      language: 'Hindi',
      tagline: 'मर्यादा पुरुषोत्तम भगवान श्री राम का जीवन दर्शन',
      description: 'Ramanand Sagar’s iconic television adaptation of the epic Hindu saga depicting the life, ideals, and battles of Lord Rama.',
      cast: 'Arun Govil, Deepika Chikhalia, Sunil Lahri, Dara Singh',
      director: 'Ramanand Sagar',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'संपूर्ण महागाथा',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'LKNHVDPKy7g',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Shri Ram Janma & Baal Leela',
          hindiTitle: 'एपिसोड 1: श्री राम जन्म व बाल लीला',
          duration: '45m 12s',
          description: 'Ayodhya celebrates the joyous birth of Lord Rama, Lakshmana, Bharata, and Shatrughna.',
          thumbnailUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
          videoId: 'LKNHVDPKy7g',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Sita Swayamvar & Dhanush Bhang',
          hindiTitle: 'एपिसोड 2: सीता स्वयंवर व शिव धनुष भंग',
          duration: '48m 20s',
          description: 'Shri Ram strings the divine bow of Lord Shiva at Mithila, winning the hand of Devi Sita.',
          thumbnailUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
          videoId: 'A2SrzL0p70w',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_mahabharat',
      title: 'Mahabharat (महाभारत - संपूर्ण गाथा)',
      hindiTitle: 'महाभारत - धर्मक्षेत्रे कुरुक्षेत्रे',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'पौराणिक महागाथा',
      language: 'Hindi',
      tagline: 'मैं समय हूं... धर्म और सत्य की महागाथा',
      description: 'B.R. Chopra’s legendary masterpiece narrating the great dynastic struggle between the Pandavas and Kauravas for the throne of Hastinapur.',
      cast: 'Nitish Bharadwaj, Mukesh Khanna, Puneet Issar, Roopa Ganguly',
      director: 'B. R. Chopra, Ravi Chopra',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'संपूर्ण महागाथा',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '5t6D0lXIVjY',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Main Samay Hoon & King Shantanu',
          hindiTitle: 'एपिसोड 1: मैं समय हूं - राजा शांतनु व गंगा',
          duration: '45m 00s',
          description: 'Time personified introduces the cosmic lineage of Hastinapur and Devavrata’s birth.',
          thumbnailUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
          videoId: '5t6D0lXIVjY',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_mann_sundar',
      title: 'Mann Sundar (मन सुंदर धारावाहिक)',
      hindiTitle: 'मन सुंदर - दंगल टीवी सुपरहिट',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'डेली पारिवारिक सोप',
      language: 'Hindi',
      tagline: 'असली सुंदरता चेहरे में नहीं, दिल में होती है',
      description: 'The journey of Ruchita, an innocent, good-hearted girl whose pure values challenge the conventional societal norms of beauty and wealth.',
      cast: 'Shruti Anand, Shivam Khajuria',
      director: 'Dangal TV Originals',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • डेली एपिसोड',
      quality: '720p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Ruchita Ki Nayi Shuruat',
          hindiTitle: 'एपिसोड 1: रुचिता की नई शुरुआत',
          duration: '22m 14s',
          description: 'Ruchita faces her family’s expectations with quiet grace and optimism.',
          thumbnailUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
          videoId: '0Kl1ucZuSZ8',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_nath',
      title: 'Nath Zewar Ya Zanjeer (नथ धारावाहिक)',
      hindiTitle: 'नथ ज़ेवर या ज़ंजीर - डेली सोप',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'डेली पारिवारिक सोप',
      language: 'Hindi',
      tagline: 'एक साहसी लड़की की सम्मान की लड़ाई',
      description: 'Mahua, a courageous village girl, fights against an oppressive social custom with unwavering pride and dignity.',
      cast: 'Chahat Pandey, Avinash Mishra',
      director: 'Dangal TV Network',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • डेली एपिसोड',
      quality: '720p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JWbnEt3xuos',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Mahua Ki Chunauti',
          hindiTitle: 'एपिसोड 1: महुआ की चुनौती',
          duration: '21m 40s',
          description: 'Mahua stands firm against local village pressure, protecting her self-respect.',
          thumbnailUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
          videoId: 'JWbnEt3xuos',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_aspirants',
      title: 'TVF Aspirants (Complete Season)',
      hindiTitle: 'एस्पिरेंट्स - यूपीएससी की तैयारी',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'वेब सीरीज़',
      language: 'Hindi',
      tagline: 'तीन दोस्तों की यूपीएससी यात्रा, संघर्ष और जीत',
      description: 'The journey of three UPSC aspirants - Abhilash, Guri, and SK - through the lanes of Old Rajinder Nagar, Delhi.',
      cast: 'Naveen Kasturia, Shivankit Parihar, Abhilash Thapliyal, Sunny Hinduja',
      director: 'Apoorv Singh Karki',
      ageRating: 'U/A 13+',
      releaseYear: '2021',
      durationOrSeasons: 'Season 1 • 5 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Mazboot Plan',
          hindiTitle: 'एपिसोड 1: मजबूत प्लान',
          duration: '44m 12s',
          description: 'Abhilash faces the harsh reality of another attempt while SK and Guri try to keep morale high.',
          thumbnailUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
          videoId: '0Kl1ucZuSZ8',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Teacher Sahi Hona Chahiye',
          hindiTitle: 'एपिसोड 2: टीचर सही होना चाहिए',
          duration: '41m 30s',
          description: 'Sandeep Bhaiya introduces the essence of balancing persistence with personal sanity.',
          thumbnailUrl: 'https://i.ytimg.com/vi/7xdt3z85hu4/hqdefault.jpg',
          videoId: '7xdt3z85hu4',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_kota_factory',
      title: 'Kota Factory (All Episodes)',
      hindiTitle: 'कोटा फैक्ट्री - आईआईटी की तैयारी',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'वेब सीरीज़',
      language: 'Hindi',
      tagline: 'भारत की पहली ब्लैक एंड व्हाइट शिक्षा सीरीज़',
      description: 'Dedicated to Shrimati SL Loney ji, Shri Irodov ji, and Maan-neey HC Verma ji, Kota Factory portrays the life of Vaibhav in Kota alongside Jeetu Bhaiya.',
      cast: 'Mayur More, Jitendra Kumar, Ranjan Raj, Alam Khan, Revathi Pillai',
      director: 'Raghav Subbu',
      ageRating: 'U/A 13+',
      releaseYear: '2019',
      durationOrSeasons: 'Season 1 • 5 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JWbnEt3xuos',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Inventory',
          hindiTitle: 'एपिसोड 1: इन्वेंट्री',
          duration: '45m 02s',
          description: 'Vaibhav arrives in Kota, gets assigned to batch A10, and meets Jeetu Bhaiya.',
          thumbnailUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
          videoId: 'JWbnEt3xuos',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_dhindora',
      title: 'Dhindora (Full Comedy Series)',
      hindiTitle: 'ढिंढोरा - भुवन बाम की कॉमेडी सीरीज़',
      category: 'tv_shows',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ड्रामा',
      language: 'Hindi',
      tagline: 'एक मिडिल-क्लास परिवार और 11 करोड़ की लॉटरी',
      description: 'A middle-class family’s everyday mundane life takes a wild, uproarious turn when the father wins an 11 Crore jackpot lottery.',
      cast: 'Bhuvan Bam, Gayatri Bhardwaj, Jeeveshu Ahluwalia, Arun Kushwah',
      director: 'Himank Gaur',
      ageRating: 'U/A 16+',
      releaseYear: '2021',
      durationOrSeasons: 'Season 1 • 8 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/Y_2y4y0kQig/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Y_2y4y0kQig/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Y_2y4y0kQig',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Lag Gayi',
          hindiTitle: 'एपिसोड 1: लग गई',
          duration: '22m 14s',
          description: 'The lottery ticket is revealed and Babloo ji undergoes unprecedented euphoria.',
          thumbnailUrl: 'https://i.ytimg.com/vi/Y_2y4y0kQig/hqdefault.jpg',
          videoId: 'Y_2y4y0kQig',
        ),
      ],
    ),

    // ----------------------------------------------------
    // 3. CATEGORY-WISE HINDI MOVIES (Full Movies 1080p & 4K)
    // ----------------------------------------------------
    // --- Action Blockbusters ---
    EntertainmentTitle(
      id: 'movie_kantara',
      title: 'Kantara (दैवीय लोक गाथा)',
      hindiTitle: 'कांतारा - दैवीय लोक गाथा',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'When faith challenges pride, the divine awakens',
      description: 'Set in the coastal forest village of Keradi, Karnataka, a fierce conflict between forest officer Murali and tribal defender Shiva awakens the ancient deity Daiva Panjurli.',
      cast: 'Rishab Shetty, Sapthami Gowda, Kishore',
      director: 'Rishab Shetty',
      ageRating: 'U/A 16+',
      releaseYear: '2022',
      durationOrSeasons: '2h 28m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'A2SrzL0p70w',
    ),
    EntertainmentTitle(
      id: 'movie_vikram_vedha',
      title: 'Vikram Vedha (फुल एक्शन थ्रिलर)',
      hindiTitle: 'विक्रम वेधा - फुल एक्शन मूवी',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'सच्चाई और अच्छाई के बीच का माइंडगेम',
      description: 'A tough police officer Vikram sets out to capture a ruthless gangster Vedha, who voluntarily surrenders and tells three gripping stories.',
      cast: 'Hrithik Roshan, Saif Ali Khan, Radhika Apte',
      director: 'Pushkar–Gayathri',
      ageRating: 'U/A 16+',
      releaseYear: '2022',
      durationOrSeasons: '2h 36m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/2v85p3b2m8c/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/2v85p3b2m8c/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '2v85p3b2m8c',
    ),
    EntertainmentTitle(
      id: 'movie_major',
      title: 'Major (अमर शहीद मेजर संदीप उन्नीकृष्णन)',
      hindiTitle: 'मेजर - 26/11 अमर शहीद की गाथा',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन देशभक्ति',
      language: 'Hindi',
      tagline: 'डू नॉट कम अप, आई विल हैंडल देम!',
      description: 'The biographical action drama on the life of Major Sandeep Unnikrishnan, who valiantly saved hundreds of hostages during the 26/11 Taj Hotel attacks.',
      cast: 'Adivi Sesh, Saiee Manjrekar, Sobhita Dhulipala, Prakash Raj',
      director: 'Sashi Kiran Tikka',
      ageRating: 'U/A 13+',
      releaseYear: '2022',
      durationOrSeasons: '2h 30m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JWbnEt3xuos',
    ),
    EntertainmentTitle(
      id: 'movie_singham_returns',
      title: 'Singham Returns (एक्शन ब्लॉकबस्टर)',
      hindiTitle: 'सिंघम रिटर्न्स - एक्शन ब्लॉकबस्टर',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'आता माझी सटकली!',
      description: 'DCP Bajirao Singham takes on corrupt political nexus in Mumbai after an honest constable is found dead with bags full of black money.',
      cast: 'Ajay Devgn, Kareena Kapoor Khan, Amole Gupte, Anupam Kher',
      director: 'Rohit Shetty',
      ageRating: 'U/A 13+',
      releaseYear: '2014',
      durationOrSeasons: '2h 22m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
    ),
    EntertainmentTitle(
      id: 'movie_ghajini',
      title: 'Ghajini (रिवेंज एक्शन थ्रिलर)',
      hindiTitle: 'गजनी - रिवेंज एक्शन थ्रिलर',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'रिवेंज एक्शन',
      language: 'Hindi',
      tagline: '15 मिनट की याददाश्त और इंतकाम की आग',
      description: 'A wealthy tycoon suffering from short-term memory loss uses polaroid photos and body tattoos to hunt down the dreaded syndicate boss Ghajini.',
      cast: 'Aamir Khan, Asin, Jiah Khan, Pradeep Rawat',
      director: 'AR Murugadoss',
      ageRating: 'U/A 16+',
      releaseYear: '2008',
      durationOrSeasons: '3h 05m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'TmxYlA26Jr4',
    ),

    // --- South Hindi Dubbed Blockbusters ---
    EntertainmentTitle(
      id: 'movie_kgf_chapter_1',
      title: 'KGF Chapter 1 (साउथ हिंदी डब्ड)',
      hindiTitle: 'केजीएफ चैप्टर 1 - रॉकी भाई',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ हिंदी डब्ड',
      language: 'Hindi',
      tagline: 'दुनिया को जो चाहिए था वो रॉकी के पास था',
      description: 'Rocky arrives in Bombay seeking wealth and power to fulfill a deathbed promise to his mother, leading him to the treacherous Kolar Gold Fields.',
      cast: 'Yash, Srinidhi Shetty, Ramachandra Raju, Anant Nag',
      director: 'Prashanth Neel',
      ageRating: 'U/A 16+',
      releaseYear: '2018',
      durationOrSeasons: '2h 36m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'A2SrzL0p70w',
    ),
    EntertainmentTitle(
      id: 'movie_pushpa',
      title: 'Pushpa: The Rise (साउथ हिंदी डब्ड)',
      hindiTitle: 'पुष्पा: द राइज - झुकेगा नहीं',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ हिंदी डब्ड',
      language: 'Hindi',
      tagline: 'पुष्पा नाम सुनके फ्लावर समझे क्या? फायर है मैं!',
      description: 'Pushpa Raj, a coolie in Seshachalam forests, rises through the ranks of the red sanders smuggling syndicate with unyielding guts and sharp wit.',
      cast: 'Allu Arjun, Rashmika Mandanna, Fahadh Faasil',
      director: 'Sukumar',
      ageRating: 'U/A 16+',
      releaseYear: '2021',
      durationOrSeasons: '2h 59m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'LKNHVDPKy7g',
    ),
    EntertainmentTitle(
      id: 'movie_sarileru_neekevvaru',
      title: 'Sarileru Neekevvaru (साउथ हिंदी डब्ड)',
      hindiTitle: 'सारिलेरू नीकेव्वरु - महेश बाबू ब्लॉकबस्टर',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ हिंदी डब्ड',
      language: 'Hindi',
      tagline: 'देश सेवा और देशभक्ति का अटूट जज़्बा',
      description: 'Major Ajay Krishna of the Indian Army arrives in Kurnool on a sensitive mission to safeguard a martyr’s family from corrupt power brokers.',
      cast: 'Mahesh Babu, Rashmika Mandanna, Vijayashanti, Prakash Raj',
      director: 'Anil Ravipudi',
      ageRating: 'U/A 13+',
      releaseYear: '2020',
      durationOrSeasons: '2h 49m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'AKiynoClCaA',
    ),
    EntertainmentTitle(
      id: 'movie_ala_vaikunthapurramuloo',
      title: 'Ala Vaikunthapurramuloo (वैकुंठपुरम)',
      hindiTitle: 'वैकुंठपुरम - अल्लू अर्जुन फैमिली ब्लॉकबस्टर',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ हिंदी डब्ड',
      language: 'Hindi',
      tagline: 'सच्चाई, स्वाभिमान और परिवार का प्यार',
      description: 'Swapped at birth by an envious clerk, Bantu grows up facing rejection until destiny leads him into the affluent household of his real father.',
      cast: 'Allu Arjun, Pooja Hegde, Tabu, Jayaram, Murali Sharma',
      director: 'Trivikram Srinivas',
      ageRating: 'U/A 13+',
      releaseYear: '2020',
      durationOrSeasons: '2h 45m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '5t6D0lXIVjY',
    ),
    EntertainmentTitle(
      id: 'movie_master',
      title: 'Master (मास्टर हिंदी डब्ड)',
      hindiTitle: 'मास्टर - थलपति विजय व विजय सेतुपति',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ हिंदी डब्ड',
      language: 'Hindi',
      tagline: 'मास्टर बनाम भवानी का महा मुकाबला',
      description: 'An alcoholic professor JD is assigned to a juvenile detention facility, where he locks horns with a ruthless gangster Bhavani who uses kids for crime.',
      cast: 'Thalapathy Vijay, Vijay Sethupathi, Malavika Mohanan',
      director: 'Lokesh Kanagaraj',
      ageRating: 'U/A 16+',
      releaseYear: '2021',
      durationOrSeasons: '2h 59m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
    ),

    // --- Comedy & Family ---
    EntertainmentTitle(
      id: 'movie_phir_hera_pheri',
      title: 'Phir Hera Pheri (फिर हेरा फेरी)',
      hindiTitle: 'फिर हेरा फेरी - 21 दिन में पैसा डबल',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: '21 दिन में पैसा डबल!',
      description: 'Raju, Shyam, and Baburao fall prey to a fraudulent double-your-money scheme orchestrated by Anuradha, putting them in immense debt to dangerous gangster Tiwari.',
      cast: 'Akshay Kumar, Suniel Shetty, Paresh Rawal, Bipasha Basu, Rimi Sen, Johnny Lever',
      director: 'Neeraj Vora',
      ageRating: 'U/A 13+',
      releaseYear: '2006',
      durationOrSeasons: '2h 33m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'TmxYlA26Jr4',
    ),
    EntertainmentTitle(
      id: 'movie_welcome',
      title: 'Welcome (वेलकम फुल मूवी)',
      hindiTitle: 'वेलकम - उदय शेट्टी व मजनू भाई',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'डॉन की शरीफ बहन से शादी की मजेदार दास्तान',
      description: 'Two underworld kingpins, Uday Shetty and Majnu Bhai, desperately look for a respectable groom for their sweet sister Sanjana.',
      cast: 'Akshay Kumar, Katrina Kaif, Nana Patekar, Anil Kapoor, Paresh Rawal, Feroz Khan',
      director: 'Anees Bazmee',
      ageRating: 'U/A 13+',
      releaseYear: '2007',
      durationOrSeasons: '2h 39m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'AKiynoClCaA',
    ),
    EntertainmentTitle(
      id: 'movie_dhamaal',
      title: 'Dhamaal (धमाल फुल मूवी)',
      hindiTitle: 'धमाल - बड़े डब्ल्यू के नीचे खजाना',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'गोवा के बड़े डब्ल्यू के नीचे छुपा खजाना!',
      description: 'Four good-for-nothing slacker buddies race against an obsessive police inspector to find 10 crore rupees buried under a mysterious big W.',
      cast: 'Sanjay Dutt, Riteish Deshmukh, Arshad Warsi, Aashish Chaudhary, Jaaved Jaaferi',
      director: 'Indra Kumar',
      ageRating: 'U',
      releaseYear: '2007',
      durationOrSeasons: '2h 17m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'LKNHVDPKy7g',
    ),
    EntertainmentTitle(
      id: 'movie_andaz_apna_apna',
      title: 'Andaz Apna Apna (अंदाज़ अपना अपना)',
      hindiTitle: 'अंदाज़ अपना अपना (4K रीमास्टर्ड)',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'क्लासिक कॉमेडी',
      language: 'Hindi',
      tagline: 'अमर और प्रेम की अमर कॉमेडी क्लासिक',
      description: 'Two irresponsible slackers, Amar and Prem, compete to woo a multimillionaire heiress named Raveena, unknowingly dodging Crime Master Gogo and Teja.',
      cast: 'Aamir Khan, Salman Khan, Raveena Tandon, Karisma Kapoor, Paresh Rawal, Shakti Kapoor',
      director: 'Rajkumar Santoshi',
      ageRating: 'U',
      releaseYear: '1994',
      durationOrSeasons: '2h 40m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'A2SrzL0p70w',
    ),
    EntertainmentTitle(
      id: 'movie_chup_chup_ke',
      title: 'Chup Chup Ke (चुप चुप के)',
      hindiTitle: 'चुप चुप के - फुल कॉमेडी मूवी',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'कर्ज से बचने का सबसे अनोखा नाटक',
      description: 'To escape insurmountable village debt, Jeetu attempts suicide but ends up caught in a Gujarati mansion pretending to be deaf and mute.',
      cast: 'Shahid Kapoor, Kareena Kapoor, Paresh Rawal, Rajpal Yadav, Suniel Shetty',
      director: 'Priyadarshan',
      ageRating: 'U',
      releaseYear: '2006',
      durationOrSeasons: '2h 44m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/5t6D0lXIVjY/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '5t6D0lXIVjY',
    ),

    // --- Romance & Emotional Dramas ---
    EntertainmentTitle(
      id: 'movie_jab_we_met',
      title: 'Jab We Met (जब वी मेट)',
      hindiTitle: 'जब वी मेट - गीत और आदित्य की प्रेम कहानी',
      category: 'movies',
      subCategory: 'romance',
      categoryLabel: 'रोमांटिक ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'सिखणी हूं मैं भटिंडा की!',
      description: 'A depressed Mumbai businessman finds a new zest for life after meeting an exuberant, free-spirited Punjabi girl on an overnight train.',
      cast: 'Shahid Kapoor, Kareena Kapoor Khan, Tarun Arora',
      director: 'Imtiaz Ali',
      ageRating: 'U',
      releaseYear: '2007',
      durationOrSeasons: '2h 22m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0Kl1ucZuSZ8',
    ),
    EntertainmentTitle(
      id: 'movie_vivah',
      title: 'Vivah (विवाह - पारिवारिक प्रेम कथा)',
      hindiTitle: 'विवाह - पारिवारिक प्रेम व संस्कार',
      category: 'movies',
      subCategory: 'romance',
      categoryLabel: 'पारिवारिक रोमांस',
      language: 'Hindi',
      tagline: 'सच्चा प्यार परीक्षा से कभी नहीं डरता',
      description: 'Poonam, a humble orphan raised by her uncle, gets engaged to Prem, an educated boy from Delhi. But a tragic accident tests their pure bond.',
      cast: 'Shahid Kapoor, Amrita Rao, Anupam Kher, Alok Nath',
      director: 'Sooraj R. Barjatya',
      ageRating: 'U',
      releaseYear: '2006',
      durationOrSeasons: '2h 45m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JWbnEt3xuos',
    ),
    EntertainmentTitle(
      id: 'movie_veer_zaara',
      title: 'Veer-Zaara (वीर-ज़ारा अमर प्रेम)',
      hindiTitle: 'वीर-ज़ारा - सरहदों के पार का अमर प्रेम',
      category: 'movies',
      subCategory: 'romance',
      categoryLabel: 'अमर प्रेम गाथा',
      language: 'Hindi',
      tagline: 'प्यार में सरहदें मिट जाती हैं',
      description: 'Veer Pratap Singh, an Indian Air Force rescue pilot, spends 22 years in a Pakistani prison to protect the honor of his true love Zaara.',
      cast: 'Shahrukh Khan, Preity Zinta, Rani Mukerji, Amitabh Bachchan',
      director: 'Yash Chopra',
      ageRating: 'U',
      releaseYear: '2004',
      durationOrSeasons: '3h 12m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'A2SrzL0p70w',
    ),

    // --- Crime, Suspense & Thrillers ---
    EntertainmentTitle(
      id: 'movie_drishyam',
      title: 'Drishyam (दृश्यम)',
      hindiTitle: 'दृश्यम - 2 और 3 अक्टूबर का सच',
      category: 'movies',
      subCategory: 'thriller',
      categoryLabel: 'सस्पेंस थ्रिलर',
      language: 'Hindi',
      tagline: 'जो दिखता है वो सच नहीं होता',
      description: 'A cable TV operator goes to astonishing psychological lengths to shield his family from law enforcement after an unexpected fatal incident.',
      cast: 'Ajay Devgn, Tabu, Shriya Saran, Rajat Kapoor',
      director: 'Nishikant Kamat',
      ageRating: 'U/A 13+',
      releaseYear: '2015',
      durationOrSeasons: '2h 43m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/TmxYlA26Jr4/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'TmxYlA26Jr4',
    ),
    EntertainmentTitle(
      id: 'movie_special_26',
      title: 'Special 26 (स्पेशल 26)',
      hindiTitle: 'स्पेशल 26 - असली सीबीआई रेड',
      category: 'movies',
      subCategory: 'thriller',
      categoryLabel: 'क्राइम थ्रिलर',
      language: 'Hindi',
      tagline: 'असली पावर वहां है जहां कोई शक न करे',
      description: 'A gang of con artists pose as CBI officers and execute bold, daylight raids on corrupt businessmen and politicians, evading the real police.',
      cast: 'Akshay Kumar, Manoj Bajpayee, Anupam Kher, Jimmy Sheirgill',
      director: 'Neeraj Pandey',
      ageRating: 'U/A 13+',
      releaseYear: '2013',
      durationOrSeasons: '2h 24m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'LKNHVDPKy7g',
    ),
    EntertainmentTitle(
      id: 'movie_kahaani',
      title: 'Kahaani (कहानी सस्पेंस थ्रिलर)',
      hindiTitle: 'कहानी - कोलकाता की गलियों में तलाश',
      category: 'movies',
      subCategory: 'thriller',
      categoryLabel: 'मिस्ट्री सस्पेंस',
      language: 'Hindi',
      tagline: 'एक गर्भवती महिला की लापता पति की खोज',
      description: 'A pregnant software engineer Vidya arrives in Kolkata during the Durga Puja festival in search of her missing husband.',
      cast: 'Vidya Balan, Parambrata Chatterjee, Nawazuddin Siddiqui',
      director: 'Sujoy Ghosh',
      ageRating: 'U/A 16+',
      releaseYear: '2012',
      durationOrSeasons: '2h 02m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/AKiynoClCaA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'AKiynoClCaA',
    ),

    // ----------------------------------------------------
    // 4. 24x7 LIVE TV CHANNELS (Verified In-App Live Streams)
    // ----------------------------------------------------
    // --- Live Movie Channels ---
    EntertainmentTitle(
      id: 'live_star_gold_hd',
      title: 'Star Gold HD (स्टार गोल्ड)',
      hindiTitle: 'स्टार गोल्ड एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'बॉलीवुड व साउथ ब्लॉकबस्टर फिल्में 24x7',
      description: '24x7 non-stop Star Gold Bollywood and South Indian blockbuster action and drama movies.',
      cast: 'Top Superstars',
      director: 'Star Network',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Gold_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Gold_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01408-amg01408c7-amgplt0747.playout.now3.amagi.tv/b4umo001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '52.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zee_cinema_hd',
      title: 'Zee Cinema HD (ज़ी सिनेमा)',
      hindiTitle: 'ज़ी सिनेमा एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'सिनेमा का ऑल टाइम फेवरेट - 24x7 ब्लॉकबस्टर्स',
      description: 'Zee Cinema brings legendary Bollywood classics and modern super-hits to your screen 24 hours a day.',
      cast: 'Bollywood Icons',
      director: 'Zee Entertainment Enterprises',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Zee_Cinema_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Zee_Cinema_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt03.tangotv.in/Dsly5z3HGOLDMINES2/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '48.9K Watching',
    ),
    EntertainmentTitle(
      id: 'live_sony_max_hd',
      title: 'Sony MAX HD (सोनी मैक्स)',
      hindiTitle: 'सोनी मैक्स एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'दीवाना बना दे - नॉनस्टॉप सुपरहिट फिल्में',
      description: 'Sony MAX HD 24x7 premier movie broadcast featuring iconic action, drama, and comedy blockbusters.',
      cast: 'Superstars of India',
      director: 'Sony Pictures Networks',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_MAX_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_MAX_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01408-amg01408c6-amgplt0747.playout.now3.amagi.tv/b4ua001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '46.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_colors_cineplex_hd',
      title: 'Colors Cineplex HD (कलर्स सिनेप्लेक्स)',
      hindiTitle: 'कलर्स सिनेप्लेक्स एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'सुपरहिट एक्शन, कॉमेडी व रोमांस मूवीज',
      description: 'Colors Cineplex HD with non-stop entertaining Bollywood and South Hindi dubbed releases.',
      cast: 'Celebrity Stars',
      director: 'Viacom18 Media',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Colors_Cineplex_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Colors_Cineplex_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cdn.pishow.tv/ott/live/337/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '39.8K Watching',
    ),
    // --- Live Entertainment Serials Channels ---
    EntertainmentTitle(
      id: 'live_star_plus_hd',
      title: 'Star Plus HD (स्टार प्लस)',
      hindiTitle: 'स्टार प्लस एचडी 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'अनुपमा, ये रिश्ता, झनक और सभी टॉप सीरियल्स 24x7',
      description: 'India\'s leading GEC channel broadcast featuring Anupamaa, Yeh Rishta Kya Kehlata Hai, and top daily soaps.',
      cast: 'TV Superstars',
      director: 'Star India Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Plus_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Plus_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://live-dangal.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '64.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_star_utsav_hd',
      title: 'Star Utsav HD (स्टार उत्सव)',
      hindiTitle: 'स्टार उत्सव 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'सदाबहार लोकप्रिय पारिवारिक धारावाहिक',
      description: 'Evergreen Hindi family serials and memorable TV stories 24 hours non-stop.',
      cast: 'Beloved Family Cast',
      director: 'Star India Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Utsav.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Utsav.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarootv/smil:shemarootvadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '41.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zee_tv_hd',
      title: 'Zee TV HD (ज़ी टीवी)',
      hindiTitle: 'ज़ी टीवी एचडी 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'कुंडली भाग्य, कुमकुम भाग्य व लोकप्रिय फैमिली शोज़',
      description: 'Zee TV live broadcast with hit family shows, drama series, and daily emotional sagas.',
      cast: 'Zee TV Stars',
      director: 'Zee Entertainment',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Zee_TV_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Zee_TV_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarooumang/smil:shemarooumangadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '58.3K Watching',
    ),
    EntertainmentTitle(
      id: 'live_sony_set_hd',
      title: 'Sony SET HD (सोनी एंटरटेनमेंट)',
      hindiTitle: 'सोनी एंटरटेनमेंट टेलीविजन 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'सीआईडी, क्राइम पेट्रोल व द कपिल शर्मा शो',
      description: 'Sony Entertainment Television live channel with CID, Crime Patrol, reality shows, and comedy.',
      cast: 'Sony Stars',
      director: 'Sony Pictures Networks',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarootv/smil:shemarootvadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '55.9K Watching',
    ),
    EntertainmentTitle(
      id: 'live_colors_tv_hd',
      title: 'Colors TV HD (कलर्स टीवी)',
      hindiTitle: 'कलर्स टीवी एचडी 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'बिग बॉस, नागिन, परिणीति व टॉप टीवी शोज़',
      description: 'Colors TV live streaming big reality entertainment, supernatural thrillers, and family soaps.',
      cast: 'Colors TV Ensemble',
      director: 'Viacom18',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Colors_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Colors_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarooumang/smil:shemarooumangadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '61.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_sony_sab_hd',
      title: 'Sony SAB HD (सोनी सब)',
      hindiTitle: 'सोनी सब एचडी 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Comedy',
      language: 'Hindi',
      tagline: 'तारक मेहता का उल्टा चश्मा, वागले की दुनिया',
      description: 'Sony SAB live lighthearted comedy, happiness, and wholesome family sitcoms 24 hours a day.',
      cast: 'Gokuldham Society',
      director: 'Sony Pictures Networks',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_SAB_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sony_SAB_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarootv/smil:shemarootvadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '49.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_b4u_movies_hd',
      title: 'B4U Movies HD (बी4यू मूवीज)',
      hindiTitle: 'बी4यू मूवीज एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'बॉलीवुड सुपरहिट फिल्में 24x7',
      description: '24x7 non-stop Hindi blockbuster cinema featuring classic Bollywood hits, romance, action, and comedy films.',
      cast: 'Bollywood Superstars',
      director: 'B4U Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Movies.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Movies.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01408-amg01408c7-amgplt0747.playout.now3.amagi.tv/b4umo001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '28.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_b4u_kadak_hd',
      title: 'B4U Kadak HD (बी4यू कड़क)',
      hindiTitle: 'बी4यू कड़क एचडी 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'साउथ इंडियन एक्शन व हिंदी ब्लॉकबस्टर्स',
      description: '24x7 non-stop South Indian Hindi dubbed movies and high-octane Bollywood action cinema.',
      cast: 'Action Stars',
      director: 'B4U Television Network',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Kadak.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Kadak.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01408-amg01408c6-amgplt0747.playout.now3.amagi.tv/b4ua001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '22.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_cinema_tv_hd',
      title: 'Cinema TV India (सिनेमा टीवी)',
      hindiTitle: 'सिनेमा टीवी इंडिया 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'सदाबहार व क्लासिक हिंदी फिल्में',
      description: '24x7 broadcast of timeless Hindi cinema, family drama, and evergreen classic movies.',
      cast: 'Golden Era Stars',
      director: 'Cinema TV Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Cinema_TV.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Cinema_TV.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cdn.pishow.tv/ott/live/337/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '19.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_goldmines_movies',
      title: 'Goldmines 2 Movies (गोल्डमाइंस)',
      hindiTitle: 'गोल्डमाइंस 2 मूवीज 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'साउथ हिंदी डब्ड ब्लॉकबस्टर्स व एक्शन',
      description: 'Goldmines Movies live channel bringing top rated South Indian Hindi dubbed blockbusters 24 hours non-stop.',
      cast: 'Goldmines Superstars',
      director: 'Goldmines Telefilms',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Goldmines.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Goldmines.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt03.tangotv.in/Dsly5z3HGOLDMINES2/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '34.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_shemaroo_filmi_gaane',
      title: 'Shemaroo Filmi Gaane (शेमारू फिल्मी गाने)',
      hindiTitle: 'शेमारू फिल्मी गाने 24x7',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Movie Music',
      language: 'Hindi',
      tagline: 'बॉलीवुड सुपरहिट मूवी गाने व स्पेशल',
      description: '24x7 non-stop classic and trending Bollywood movie song tracks, musical stories, and star specials.',
      cast: 'Legendary Singers',
      director: 'Shemaroo Entertainment',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Filmi_Gaane.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Filmi_Gaane.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://prod-runn.cdn.runn.tv/shemaroo/stream/smrfgn/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '17.6K Watching',
    ),

    // --- Live Entertainment & Serials Channels ---
    EntertainmentTitle(
      id: 'live_shemaroo_tv_hd',
      title: 'Shemaroo TV HD (शेमारू टीवी)',
      hindiTitle: 'शेमारू टीवी - धारावाहिक व क्राइम 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'लोकप्रिय पारिवारिक धारावाहिक, क्राइम व कॉमेडी',
      description: '24x7 continuous stream of popular Hindi family dramas, crime investigation shows, and comedy serials.',
      cast: 'Shemaroo Ensemble',
      director: 'Shemaroo Entertainment',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Shemaroo_TV.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Shemaroo_TV.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarootv/smil:shemarootvadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '31.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_shemaroo_umang_hd',
      title: 'Shemaroo Umang HD (शेमारू उमंग)',
      hindiTitle: 'शेमारू उमंग - डेली सोप्स 24x7',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'भावुक पारिवारिक व रोमांटिक धारावाहिक 24x7',
      description: '24x7 heartfelt Hindi family dramas, daily soaps, and emotional romances direct from Shemaroo Umang.',
      cast: 'Umang Stars',
      director: 'Shemaroo Entertainment',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Shemaroo_Umang.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Shemaroo_Umang.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://airtelapp.shemaroo.com/shemarooumang/smil:shemarooumangadp.smil/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '24.9K Watching',
    ),
    EntertainmentTitle(
      id: 'live_dangal_tv',
      title: 'Dangal TV (दंगल टीवी)',
      hindiTitle: 'दंगल टीवी - पारिवारिक धारावाहिक',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Entertainment',
      language: 'Hindi',
      tagline: 'भारत का सबसे लोकप्रिय पारिवारिक मनोरंजन चैनल',
      description: '24x7 continuous stream of popular Hindi family dramas, mythological sagas, and entertainment shows from Dangal TV network.',
      cast: 'Dangal Stars and Ensemble',
      director: 'Enterr10 Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Dangal.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Dangal.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://live-dangal.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '115.6K Watching',
    ),

    // --- Live News Channels ---
    EntertainmentTitle(
      id: 'live_aaj_tak_hd',
      title: 'Aaj Tak HD (आज तक एचडी)',
      hindiTitle: 'आज तक एचडी 24x7 लाइव',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: '24x7 सबसे तेज़ लाइव न्यूज़ और डिबेट्स',
      description: '24x7 Non-stop live breaking news, prime time debates, national elections, and ground investigations direct from India Today group.',
      cast: 'Anjana Om Kashyap, Shweta Singh, Chitra Tripathi',
      director: 'India Today Group',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aaj_Tak_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aaj_Tak_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://feeds.intoday.in/aajtak/api/aajtakhd/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '142.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_india_tv',
      title: 'India TV HD (इंडिया टीवी लाइव)',
      hindiTitle: 'इंडिया टीवी एचडी 24x7 लाइव',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: 'आप की अदालत और देश की हर बड़ी खबर',
      description: '24x7 direct live stream of India TV featuring Rajat Sharma’s iconic Aap Ki Adalat, Superfast 200, and comprehensive nationwide reports.',
      cast: 'Rajat Sharma and Senior Editors',
      director: 'Independent News Service',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/India_TV.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/India_TV.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://vg-indiatv-waves.vgcdn.net/vglive-sk-394591/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '98.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_abp_news',
      title: 'ABP News HD (एबीपी न्यूज़)',
      hindiTitle: 'एबीपी न्यूज़ 24x7 लाइव',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: 'देश की हर बड़ी खबर और सटीक विश्लेषण',
      description: 'Non-stop 24x7 live coverage of national politics, elections, ground investigations, and state bulletins from ABP Network.',
      cast: 'Senior Editors and Analysts',
      director: 'ABP Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/ABP_News.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/ABP_News.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://abpmitv.akamaized.net/hls/live/2042842/abpnews/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '76.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_ndtv_india',
      title: 'NDTV India HD (एनडीटीवी इंडिया)',
      hindiTitle: 'एनडीटीवी इंडिया 24x7 लाइव',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: 'सटीक और निष्पक्ष समाचार 24 घंटे लाइव',
      description: 'NDTV India brings premier 24x7 news bulletins, ground reports, election analysis, and special investigations.',
      cast: 'Senior Editorial Board',
      director: 'NDTV Ltd',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/NDTV_India.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/NDTV_India.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://ndtvindiaelemarchana.akamaized.net/hls/live/2003679/ndtvindia/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '84.2K Watching',
    ),

    // --- Live Music Channels ---
    EntertainmentTitle(
      id: 'live_b4u_music',
      title: 'B4U Music HD (बी4यू म्यूजिक)',
      hindiTitle: 'बी4यू म्यूजिक एचडी 24x7',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'लेटेस्ट बॉलीवुड गाने व चार्टबस्टर्स',
      description: 'Non-stop top Bollywood music videos, exclusive artist interviews, and party chartbusters 24 hours a day.',
      cast: 'Top Bollywood Artists',
      director: 'B4U Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Music.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Music.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01408-amg01408c5-amgplt0747.playout.now3.amagi.tv/b4um001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '16.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_7x_music',
      title: '7X Music HD (7X म्यूजिक)',
      hindiTitle: '7X म्यूजिक 24x7 लाइव',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'पॉप व युवा बॉलीवुड धुनें 24x7',
      description: 'Youthful Hindi pop tracks, high-energy party songs, and popular remixes non-stop.',
      cast: 'Pop Stars',
      director: '7X Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/7X_Music.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/7X_Music.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://7xshreeshyam.akamaized.net/7XPunjabi/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '13.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9x_jalwa',
      title: '9X Jalwa HD (9X जलवा)',
      hindiTitle: '9X जलवा - सदाबहार हिट्स',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'सदाबहार रेट्रो बॉलीवुड मेलोडीज',
      description: 'Timeless classic and retro Hindi melodies from the golden era of Bollywood cinema.',
      cast: 'Golden Era Musicians',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Jalwa.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Jalwa.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://wiselp.wiseplayout.com/9X_Jalwa/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '15.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9xm_music',
      title: '9XM (नाइन एक्स एम)',
      hindiTitle: '9XM - नॉन-स्टॉप बॉलीवुड म्यूजिक',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'लेटेस्ट बॉलीवुड हिट्स, पार्टी ट्रैक्स और मज़ा',
      description: 'India’s favorite Bollywood music channel streaming 24x7 chartbuster songs, animated humor with Bade-Chote, and latest music videos.',
      cast: 'Bade-Chote, Top Singers',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9XM.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9XM.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://wiselp.wiseplayout.com/9XM/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '92.1K Watching',
    ),

    // ----------------------------------------------------
    // 5. ANIME & KIDS (Verified In-App Streams)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'anime_motu_patlu',
      title: 'Motu Patlu & Mystery of Nagmani (Hindi Animation)',
      hindiTitle: 'मोटू पतलू और नागमणि का रहस्य (फुल मूवी)',
      category: 'anime',
      subCategory: 'all',
      categoryLabel: 'Hindi Animation',
      language: 'Hindi',
      tagline: 'फुरफुरी नगर की सबसे बड़ी जादुई यात्रा',
      description: 'Motu and Patlu embark on a high-stakes adventure across mysterious lands to protect the legendary Nagmani from greedy bandits.',
      cast: 'Motu, Patlu, Dr. Jhatka, Inspector Chingam, Ghasitaram',
      director: 'Suhas Kadav',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '1h 22m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/g3qYITvlhrM/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/g3qYITvlhrM/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'g3qYITvlhrM',
    ),
    EntertainmentTitle(
      id: 'kids_chhota_bheem',
      title: 'Chhota Bheem (Dholakpur Cinema)',
      hindiTitle: 'छोटा भीम - ढोलकपुर एडवेंचर',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Kids Animation',
      language: 'Hindi',
      tagline: 'लड्डू की शक्ति और ढोलकपुर की रक्षा',
      description: 'Bheem and his group of friends defend the prosperous kingdom of Dholakpur from evil warlords, giant sorcerers, and forest beasts.',
      cast: 'Bheem, Chutki, Raju, Jaggu, Kalia',
      director: 'Rajiv Chilaka',
      ageRating: 'U',
      releaseYear: '2022',
      durationOrSeasons: '1h 35m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/0VVYLLk_N1s/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0VVYLLk_N1s/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '0VVYLLk_N1s',
    ),
  ];

  void _playTitle(EntertainmentTitle title, [int? episodeIdx]) {
    _addToHistory(title.id);

    // If it's a multi-episode show and episodeIdx was passed
    String? epVideoId = title.videoId;
    String? epStreamUrl = title.streamUrl;
    String epTitle = title.title;

    if (title.episodes != null && title.episodes!.isNotEmpty && episodeIdx != null) {
      final ep = title.episodes![episodeIdx.clamp(0, title.episodes!.length - 1)];
      epVideoId = ep.videoId ?? title.videoId;
      epStreamUrl = ep.streamUrl ?? title.streamUrl;
      epTitle = '${title.title} - ${ep.title}';
    }

    OttPlayerScreen.playMedia(
      context,
      title: epTitle,
      subtitle: title.tagline,
      youtubeId: epVideoId,
      streamUrl: epStreamUrl,
      category: title.categoryLabel,
      quality: title.quality,
    );
  }

  void _playLiveChannel(Map<String, String> channel) {
    _addToHistory(channel['id'] ?? 'live_channel');
    OttPlayerScreen.playMedia(
      context,
      title: channel['hindiName'] ?? channel['name'] ?? 'Live Channel',
      subtitle: channel['tagline'] ?? '24x7 Live Stream',
      streamUrl: channel['streamUrl'],
      category: channel['category'] ?? 'Live TV',
      quality: channel['quality'] ?? '1080p Full HD',
    );
  }

  void _openTitleDetails(EntertainmentTitle title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _buildDetailsSheet(title),
    );
  }

  void _openShortDramaScreen([String cat = 'Trending']) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShortDramaCategoryScreen(initialCategory: cat),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final lang = LanguageService();

        // Filtered catalog
        final q = _searchQuery.trim().toLowerCase();
        final filteredList = _catalog.where((t) {
          final matchesCategory = _selectedCategory == 'all' ||
              t.category == _selectedCategory ||
              (_selectedCategory == 'ott' && (t.category == 'movies' || t.category == 'tv_shows' || t.category == 'dramas'));
          final matchesLang = _selectedLanguage == 'All' || t.language == _selectedLanguage;
          final matchesMovieSubCat = _selectedCategory != 'movies' ||
              _selectedMovieSubCategory == 'all' ||
              t.subCategory == _selectedMovieSubCategory;
          final matchesLiveSubCat = _selectedCategory != 'live_tv' ||
              _selectedLiveSubCategory == 'all' ||
              t.subCategory == _selectedLiveSubCategory;
          final matchesSearch = q.isEmpty ||
              t.title.toLowerCase().contains(q) ||
              t.hindiTitle.toLowerCase().contains(q) ||
              t.tagline.toLowerCase().contains(q) ||
              t.categoryLabel.toLowerCase().contains(q) ||
              t.cast.toLowerCase().contains(q);
          return matchesCategory && matchesLang && matchesMovieSubCat && matchesLiveSubCat && matchesSearch;
        }).toList();

        final shortDramas = OpenOttResolverService.viralShortDramas;
        final filteredShortDramas = (_selectedCategory == 'dramas' || _selectedCategory == 'ott' || _selectedCategory == 'all' || q.isNotEmpty)
            ? shortDramas.where((d) {
                if (q.isEmpty) return _selectedCategory == 'dramas' || _selectedCategory == 'ott';
                return d.title.toLowerCase().contains(q) ||
                    d.hindiTitle.toLowerCase().contains(q) ||
                    d.genre.toLowerCase().contains(q) ||
                    d.tagline.toLowerCase().contains(q);
              }).toList()
            : <ShortDramaSeries>[];

        final bool isFiltering = _selectedCategory != 'all' || q.isNotEmpty;

        final moviesList = _catalog.where((t) => t.category == 'movies').toList();
        final seriesList = _catalog.where((t) => t.category == 'tv_shows').toList();
        final liveList = _catalog.where((t) => t.category == 'live_tv').toList();
        final animeList = _catalog.where((t) => t.category == 'anime').toList();
        final kidsList = _catalog.where((t) => t.category == 'kids').toList();

        // Continue Watching items (curated + user history)
        final continueWatchingItems = [
          {
            'title': 'Kantara',
            'time': '1h 12m left',
            'progress': 0.45,
            'image': 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'movie_kantara')),
          },
          {
            'title': 'Mere Humsafar - Ep 05',
            'time': '12m left',
            'progress': 0.65,
            'image': 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'drama_mere_humsafar')),
          },
          {
            'title': 'TVF Aspirants - Ep 02',
            'time': '28m left',
            'progress': 0.35,
            'image': 'https://i.ytimg.com/vi/7xdt3z85hu4/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'series_aspirants'), 1),
          },
        ];

        return Scaffold(
          backgroundColor: const Color(0xFF070B14),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ==========================================
              // 1. TOP HEADER APP BAR (Screen 1 Mockup)
              // Left: Logo + "MSIXA Entertainment"
              // Right: Search icon, Profile avatar
              // ==========================================
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Glowing Gradient "M" Logo
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00E5FF).withOpacity(0.4),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  'M',
                                  style: GoogleFonts.syne(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Header Text: MSIXA Entertainment
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MSIXA',
                                  style: GoogleFonts.syne(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  'Entertainment',
                                  style: GoogleFonts.outfit(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),

                            // Search Icon Button
                            IconButton(
                              icon: Icon(
                                _isSearching ? Icons.close_rounded : Icons.search_rounded,
                                color: Colors.white,
                                size: 22,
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

                            // Profile Avatar Button (Screen 3 Navigation)
                            GestureDetector(
                              onTap: _openProfile,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                                  ),
                                ),
                                child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),

                        // Search Input (when active)
                        if (_isSearching) ...[
                          const SizedBox(height: 10),
                          Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF131A2A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.5)),
                            ),
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Search movies, shows, live TV...',
                                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                                border: InputBorder.none,
                                icon: const Icon(Icons.search_rounded, color: Color(0xFF00E5FF), size: 18),
                              ),
                              onChanged: (val) => setState(() => _searchQuery = val),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),

                        // ==========================================
                        // 2. HORIZONTAL FILTER PILLS (Screen 1)
                        // [For You], [Movies], [OTT], [Dramas], [Live TV]
                        // ==========================================
                        SizedBox(
                          height: 34,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildPill('all', '🏠 For You'),
                              _buildPill('movies', '🎬 Movies'),
                              _buildPill('ott', '🥞 OTT'),
                              _buildPill('dramas', '🎭 Dramas'),
                              _buildPill('live_tv', '📺 Live TV'),
                              _buildPill('tv_shows', '📡 TV Shows'),
                              _buildPill('anime', '⚡ Anime'),
                              _buildPill('kids', '🧸 Kids'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (isFiltering)
                ..._buildFilteredViewSlivers(filteredList, filteredShortDramas, lang)
              else ...[
              // ==========================================
              // 3. HERO BILLBOARD SPOTLIGHT (Screen 1 Mockup)
              // "Tere Bin" / Trending Drama Banner - DIRECT PLAY ON CLICK
              // ==========================================
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  height: 195,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C4DFF).withOpacity(0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Background Poster
                        CachedNetworkImage(
                          imageUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          placeholder: (_, __) => Container(color: const Color(0xFF101726)),
                          errorWidget: (_, __, ___) => Container(
                            color: const Color(0xFF141C2E),
                            child: const Center(
                              child: Icon(Icons.movie_filter_rounded, color: Colors.white24, size: 28),
                            ),
                          ),
                        ),

                        // Gradient Shade Overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withOpacity(0.85),
                                Colors.black.withOpacity(0.2),
                                Colors.transparent,
                                Colors.black.withOpacity(0.85),
                              ],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              stops: const [0.0, 0.45, 0.7, 1.0],
                            ),
                          ),
                        ),

                        // Billboard Content
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title cursive/stylized
                              Text(
                                'Tere Bin',
                                style: GoogleFonts.cookie(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              // Pill Badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C4DFF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'TRENDING DRAMA',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Genre Tags
                              const Text(
                                'Romance • Drama • Family',
                                style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 10),

                              // Capsule Action: Watch Now Button - DIRECT PLAY
                              GestureDetector(
                                onTap: () => _playTitle(_catalog.firstWhere((t) => t.id == 'drama_tere_bin')),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.play_arrow_rounded, color: Colors.black, size: 18),
                                      SizedBox(width: 4),
                                      Text(
                                        'Watch Now',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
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
              ),

              // Billboard Dot Indicator
              SliverToBoxAdapter(
                child: Center(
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
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 18)),

              // ==========================================
              // 4. 8 QUICK NAVIGATION TILES (Screen 1 Mockup)
              // Row 1: Movies, OTT Series, Live TV, Dramas
              // Row 2: TV Shows, Short Drama, Anime, Kids
              // ==========================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Row 1
                      Row(
                        children: [
                          _buildQuickTile(
                            icon: Icons.movie_creation_rounded,
                            iconColor: const Color(0xFF00E5FF),
                            title: 'Movies',
                            onTap: () => setState(() => _selectedCategory = 'movies'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.layers_rounded,
                            iconColor: const Color(0xFF7C4DFF),
                            title: 'OTT Series',
                            onTap: () => setState(() => _selectedCategory = 'ott'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.live_tv_rounded,
                            iconColor: const Color(0xFFF59E0B),
                            title: 'Live TV',
                            onTap: () => setState(() => _selectedCategory = 'live_tv'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.theater_comedy_rounded,
                            iconColor: const Color(0xFFFFD600),
                            title: 'Dramas',
                            onTap: () => setState(() => _selectedCategory = 'dramas'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Row 2
                      Row(
                        children: [
                          _buildQuickTile(
                            icon: Icons.tv_rounded,
                            iconColor: const Color(0xFF3B82F6),
                            title: 'TV Shows',
                            onTap: () => setState(() => _selectedCategory = 'tv_shows'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.flash_on_rounded,
                            iconColor: const Color(0xFFFF007A),
                            title: 'Short Drama',
                            onTap: () => _openShortDramaScreen('Trending'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.auto_awesome_rounded,
                            iconColor: const Color(0xFFD946EF),
                            title: 'Anime',
                            onTap: () => setState(() => _selectedCategory = 'anime'),
                          ),
                          const SizedBox(width: 8),
                          _buildQuickTile(
                            icon: Icons.child_care_rounded,
                            iconColor: const Color(0xFF10B981),
                            title: 'Kids',
                            onTap: () => setState(() => _selectedCategory = 'kids'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 22)),

              // ==========================================
              // 5. CONTINUE WATCHING (Screen 1 Mockup)
              // Header: Continue Watching | See All >
              // 16:9 thumbnails with bottom progress bar & play button
              // ==========================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Continue Watching',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
                        child: const Text(
                          'See All >',
                          style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // Continue Watching Horizontal List
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: continueWatchingItems.length,
                    itemBuilder: (context, index) {
                      final item = continueWatchingItems[index];
                      return Container(
                        width: 175,
                        margin: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: item['action'] as VoidCallback,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 16:9 Thumbnail Frame
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      CachedNetworkImage(
                                        imageUrl: item['image'] as String,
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
                                            child: Icon(Icons.movie_outlined, color: Colors.white24, size: 24),
                                          ),
                                        ),
                                      ),
                                      // Dark shade
                                      Container(color: Colors.black.withOpacity(0.35)),
                                      // Center Play Icon Button
                                      Center(
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.65),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white70, width: 1.2),
                                          ),
                                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                                        ),
                                      ),
                                      // Bottom Progress Bar
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        child: LinearProgressIndicator(
                                          value: item['progress'] as double,
                                          backgroundColor: Colors.white24,
                                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
                                          minHeight: 3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Title
                              Text(
                                item['title'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Time left
                              Text(
                                item['time'] as String,
                                style: const TextStyle(color: Colors.white54, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 6. POPULAR SHORT DRAMAS (Screen 2 preview)
              // ==========================================
              _buildSectionHeader('Popular Short Dramas', () => _openShortDramaScreen('Trending')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: shortDramas.length,
                    itemBuilder: (context, index) {
                      final drama = shortDramas[index];
                      return Container(
                        width: 130,
                        margin: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ShortDramaPlayerScreen(
                                  series: drama,
                                  initialEpisodeIndex: 0,
                                ),
                              ),
                            );
                          },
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
                                      Positioned(
                                        top: 6,
                                        left: 6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF7C4DFF),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'MSIXA HD',
                                            style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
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
                                drama.hindiTitle.isNotEmpty ? drama.hindiTitle : drama.title,
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 7. 24x7 LIVE MOVIE CHANNELS (लाइव मूवी चैनल्स)
              // ==========================================
              _buildSectionHeader('🔴 24x7 Live Movie Channels', () => setState(() => _selectedCategory = 'movies')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveMovieChannels),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 8. BLOCKBUSTER MOVIES (Full Movies HD & 4K)
              // ==========================================
              _buildSectionHeader('Blockbuster Movies', () => setState(() => _selectedCategory = 'movies')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow(moviesList),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 9. 24x7 LIVE ENTERTAINMENT & SERIALS CHANNELS
              // ==========================================
              _buildSectionHeader('🔴 24x7 Live Serials & Shows', () => setState(() => _selectedCategory = 'live_tv')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveEntertainmentChannels),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 10. TOP WEB SERIES & DAILY SERIALS
              // ==========================================
              _buildSectionHeader('Top Web Series & Daily Serials', () => setState(() => _selectedCategory = 'tv_shows')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow(seriesList),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 11. ANIME & KIDS SPECIALS
              // ==========================================
              _buildSectionHeader('Anime & Kids Specials', () => setState(() => _selectedCategory = 'kids')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow([...animeList, ...kidsList]),
              const SliverToBoxAdapter(child: SizedBox(height: 36)),
              ],
            ],
          ),
        );
      },
    );
  }

  String _categoryDisplayName(String cat) {
    switch (cat) {
      case 'movies':
        return 'Movies Library';
      case 'ott':
        return 'OTT Movies & Series';
      case 'dramas':
        return 'Dramas';
      case 'live_tv':
        return '24x7 Live TV';
      case 'tv_shows':
        return 'TV Shows & Web Series';
      case 'anime':
        return 'Anime';
      case 'kids':
        return 'Kids Specials';
      default:
        return 'All Entertainment';
    }
  }

  List<Widget> _buildFilteredViewSlivers(
    List<EntertainmentTitle> filteredList,
    List<ShortDramaSeries> filteredShortDramas,
    LanguageService lang,
  ) {
    final totalCount = filteredList.length + filteredShortDramas.length;
    final headerText = _searchQuery.trim().isNotEmpty
        ? 'Results for "${_searchQuery.trim()}" ($totalCount)'
        : '${_categoryDisplayName(_selectedCategory)} ($totalCount)';

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  headerText,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = 'all';
                    _selectedMovieSubCategory = 'all';
                    _selectedLiveSubCategory = 'all';
                    _searchQuery = '';
                    _searchController.clear();
                    _isSearching = false;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.clear_all_rounded, color: Color(0xFF00E5FF), size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Show All',
                        style: TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // IF MOVIES TAB: Render Live Movie Channels Carousel + Genre Sub-Filter Tabs
      if (_selectedCategory == 'movies' && _searchQuery.isEmpty) ...[
        _buildSectionHeader('🔴 24x7 Live Movie Channels', () {}),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveMovieChannels),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),

        // Movie Sub-Category Pills
        SliverToBoxAdapter(
          child: SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSubCategoryPill(
                  label: '🎬 सभी फिल्में',
                  isSelected: _selectedMovieSubCategory == 'all',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'all'),
                ),
                _buildSubCategoryPill(
                  label: '💥 एक्शन',
                  isSelected: _selectedMovieSubCategory == 'action',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'action'),
                ),
                _buildSubCategoryPill(
                  label: '🔥 साउथ डब्ड',
                  isSelected: _selectedMovieSubCategory == 'south_dubbed',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'south_dubbed'),
                ),
                _buildSubCategoryPill(
                  label: '😂 कॉमेडी',
                  isSelected: _selectedMovieSubCategory == 'comedy',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'comedy'),
                ),
                _buildSubCategoryPill(
                  label: '❤️ रोमांस',
                  isSelected: _selectedMovieSubCategory == 'romance',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'romance'),
                ),
                _buildSubCategoryPill(
                  label: '🕵️‍♂️ क्राइम थ्रिलर',
                  isSelected: _selectedMovieSubCategory == 'thriller',
                  onTap: () => setState(() => _selectedMovieSubCategory = 'thriller'),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
      ],

      // IF LIVE TV TAB: Render Live Sub-Category Filter Tabs
      if (_selectedCategory == 'live_tv' && _searchQuery.isEmpty) ...[
        SliverToBoxAdapter(
          child: SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSubCategoryPill(
                  label: '📺 सभी लाइव टीवी',
                  isSelected: _selectedLiveSubCategory == 'all',
                  onTap: () => setState(() => _selectedLiveSubCategory = 'all'),
                ),
                _buildSubCategoryPill(
                  label: '🎬 मूवी चैनल्स',
                  isSelected: _selectedLiveSubCategory == 'movies',
                  onTap: () => setState(() => _selectedLiveSubCategory = 'movies'),
                ),
                _buildSubCategoryPill(
                  label: '🎭 सीरियल्स व शोज़',
                  isSelected: _selectedLiveSubCategory == 'serials',
                  onTap: () => setState(() => _selectedLiveSubCategory = 'serials'),
                ),
                _buildSubCategoryPill(
                  label: '🎵 म्यूजिक चैनल्स',
                  isSelected: _selectedLiveSubCategory == 'music',
                  onTap: () => setState(() => _selectedLiveSubCategory = 'music'),
                ),
                _buildSubCategoryPill(
                  label: '📰 न्यूज़ चैनल्स',
                  isSelected: _selectedLiveSubCategory == 'news',
                  onTap: () => setState(() => _selectedLiveSubCategory = 'news'),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
      ],

      // IF TV SHOWS TAB: Render Live Entertainment Channels Carousel
      if (_selectedCategory == 'tv_shows' && _searchQuery.isEmpty) ...[
        _buildSectionHeader('🔴 24x7 Live Serials Channels', () {}),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveEntertainmentChannels),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),
      ],
      if (totalCount == 0)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: Column(
              children: [
                const Icon(Icons.movie_filter_outlined, color: Colors.white24, size: 54),
                const SizedBox(height: 12),
                Text(
                  lang.isHindi ? 'कोई वीडियो नहीं मिला' : 'No matching titles found',
                  style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedCategory = 'all';
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                  child: const Text('Reset Filter', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      if (filteredList.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: _selectedCategory == 'live_tv' ? 1.25 : 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final t = filteredList[index];
                return GestureDetector(
                  onTap: () => _playTitle(t),
                  onLongPress: () => _openTitleDetails(t),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF101726),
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
                                  imageUrl: t.posterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(color: const Color(0xFF141C2E)),
                                  errorWidget: (_, __, ___) => Container(
                                    color: const Color(0xFF141C2E),
                                    child: const Center(child: Icon(Icons.movie_outlined, color: Colors.white24, size: 28)),
                                  ),
                                ),
                                Container(color: Colors.black.withOpacity(0.22)),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: t.isLive
                                          ? const Color(0xFFE50914)
                                          : (t.quality.contains('4K') ? const Color(0xFFD97706) : const Color(0xFF059669)),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      t.isLive ? 'LIVE' : t.quality,
                                      style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                if (t.episodes != null && t.episodes!.isNotEmpty)
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: GestureDetector(
                                      onTap: () => _openTitleDetails(t),
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.65),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.list_rounded, color: Color(0xFF00E5FF), size: 15),
                                      ),
                                    ),
                                  ),
                                Center(
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white70, width: 1.2),
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 24),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.isLive ? t.viewerCount : '${t.categoryLabel} • ${t.durationOrSeasons}',
                                style: TextStyle(
                                  color: t.isLive ? const Color(0xFF00E5FF) : Colors.white54,
                                  fontSize: 10,
                                ),
                                maxLines: 1,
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
              childCount: filteredList.length,
            ),
          ),
        ),
      if (filteredShortDramas.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Short Dramas (${filteredShortDramas.length})',
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => _openShortDramaScreen('Trending'),
                  child: const Text('Explore All >', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final d = filteredShortDramas[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShortDramaPlayerScreen(series: d, initialEpisodeIndex: 0),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF101726),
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
                                  imageUrl: d.posterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(color: const Color(0xFF141C2E)),
                                  errorWidget: (_, __, ___) => Container(color: const Color(0xFF141C2E)),
                                ),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: const Color(0xFF7C4DFF), borderRadius: BorderRadius.circular(4)),
                                    child: Text(d.genre, style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('${d.totalEpisodes} • ${d.views}', style: const TextStyle(color: Colors.white54, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: filteredShortDramas.length,
            ),
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 36)),
    ];
  }

  // ==========================================
  // HELPER WIDGETS
  // ==========================================
  Widget _buildPill(String id, String label) {
    final isSelected = _selectedCategory == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
            width: isSelected ? 1.2 : 0.8,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 74,
          decoration: BoxDecoration(
            color: const Color(0xFF101726),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
              child: const Text(
                'See All >',
                style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalTitlesRow(List<EntertainmentTitle> titles) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: titles.length,
          itemBuilder: (context, index) {
            final t = titles[index];
            return Container(
              width: 130,
              margin: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => _playTitle(t),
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
                              imageUrl: t.posterUrl,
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
                                  child: Icon(Icons.movie_outlined, color: Colors.white24, size: 24),
                                ),
                              ),
                            ),
                            // Quality Badge
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: t.quality.contains('4K') ? const Color(0xFFD97706) : const Color(0xFF059669),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  t.quality,
                                  style: const TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            // Play Overlay Button
                            Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white70),
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.title,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.durationOrSeasons,
                      style: const TextStyle(color: Colors.white54, fontSize: 10),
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

  Widget _buildLiveTvRow(List<EntertainmentTitle> liveList) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 145,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: liveList.length,
          itemBuilder: (context, index) {
            final ch = liveList[index];
            return Container(
              width: 190,
              margin: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => _playTitle(ch),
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
                              imageUrl: ch.posterUrl,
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
                                  child: Icon(Icons.live_tv_rounded, color: Colors.white24, size: 24),
                                ),
                              ),
                            ),
                            Container(color: Colors.black.withOpacity(0.35)),
                            // RED LIVE PULSE BADGE
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE50914),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.circle, color: Colors.white, size: 6),
                                    SizedBox(width: 4),
                                    Text(
                                      'LIVE',
                                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Center Play Icon
                            Center(
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white70),
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ch.title,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      ch.viewerCount,
                      style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.w600),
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

  Widget _buildVerifiedLiveChannelsCarousel(List<Map<String, String>> channels) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 155,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final ch = channels[index];
            return Container(
              width: 195,
              margin: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => _playLiveChannel(ch),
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
                              imageUrl: ch['logo'] ?? '',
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
                                  child: Icon(Icons.live_tv_rounded, color: Colors.white24, size: 24),
                                ),
                              ),
                            ),
                            Container(color: Colors.black.withOpacity(0.40)),
                            // RED LIVE BADGE
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE50914),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.circle, color: Colors.white, size: 6),
                                    SizedBox(width: 4),
                                    Text(
                                      'LIVE',
                                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Quality Pill
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Text(
                                  ch['quality'] ?? '1080p',
                                  style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 8.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            // Center Play Icon
                            Center(
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.65),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white70),
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ch['hindiName'] ?? ch['name'] ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.remove_red_eye_rounded, color: Color(0xFF00E5FF), size: 10),
                        const SizedBox(width: 4),
                        Text(
                          '${ch['viewerCount'] ?? ''} watching',
                          style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ],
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

  Widget _buildSubCategoryPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFF00E5FF) : Colors.white12,
            width: isSelected ? 1.2 : 0.8,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TITLE DETAILS BOTTOM SHEET MODAL
  // With Episode Selector & Instant Play
  // ==========================================
  Widget _buildDetailsSheet(EntertainmentTitle title) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1322),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poster Banner Frame
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: title.bannerUrl,
                            fit: BoxFit.cover,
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
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ),
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                _playTitle(title);
                              },
                              child: Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00E5FF),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00E5FF).withOpacity(0.5),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 36),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title & Meta Info
                  Text(
                    title.title,
                    style: GoogleFonts.syne(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          title.quality,
                          style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(title.releaseYear, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(width: 8),
                      Text(title.ageRating, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(width: 8),
                      Text(title.durationOrSeasons, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Watch Now Big Button
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 24),
                      label: Text(
                        title.availabilityLabel,
                        style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _playTitle(title);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Synopsis Description
                  Text(
                    title.description,
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Text('Cast: ${title.cast}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  Text('Director: ${title.director}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                  const SizedBox(height: 20),

                  // Multi-Episode List (if available)
                  if (title.episodes != null && title.episodes!.isNotEmpty) ...[
                    Text(
                      'Episodes (${title.episodes!.length})',
                      style: GoogleFonts.syne(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(title.episodes!.length, (idx) {
                      final ep = title.episodes![idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141D30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 60,
                              height: 40,
                              child: CachedNetworkImage(
                                imageUrl: ep.thumbnailUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Container(
                                  color: const Color(0xFF141C2E),
                                  child: const Center(
                                    child: SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(strokeWidth: 1.2, color: Colors.white24),
                                    ),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Container(
                                  color: const Color(0xFF141C2E),
                                  child: const Center(
                                    child: Icon(Icons.play_circle_outline_rounded, color: Colors.white24, size: 18),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            ep.title,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            ep.duration,
                            style: const TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          trailing: const Icon(Icons.play_circle_outline_rounded, color: Color(0xFF00E5FF), size: 26),
                          onTap: () {
                            Navigator.pop(context);
                            _playTitle(title, idx);
                          },
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
