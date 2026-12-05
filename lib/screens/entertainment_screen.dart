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
  String _selectedCategory = 'all'; // 'all', 'movies', 'ott', 'dramas', 'live_tv', 'tv_shows', 'devotional', 'anime', 'kids'
  String _selectedMovieSubCategory = 'all'; // 'all', 'action', 'south_dubbed', 'comedy', 'romance', 'thriller'
  String _selectedLiveSubCategory = 'all'; // 'all', 'movies', 'serials', 'music', 'news'
  String _selectedDevotionalSubCategory = 'all'; // 'all', 'ramayan', 'mahabharat', 'krishna', 'shiv', 'hanuman', 'aarti'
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
      posterUrl: 'https://i.ytimg.com/vi/bAWfdP2lQ_M/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/bAWfdP2lQ_M/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Now',
      videoId: 'bAWfdP2lQ_M',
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
      posterUrl: 'https://i.ytimg.com/vi/1cPOKARElgs/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/1cPOKARElgs/hqdefault.jpg',
      providerName: 'MSIXA Original',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Now',
      videoId: '1cPOKARElgs',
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
      posterUrl: 'https://i.ytimg.com/vi/3lAlQ__9XuA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/3lAlQ__9XuA/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '3lAlQ__9XuA',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Gokuldham Diwali Celebration',
          hindiTitle: 'एपिसोड 1: गोकुलधाम में दिवाली का जश्न',
          duration: '22m 10s',
          description: 'Gokuldham gears up for Diwali festivities as Jethalal faces unexpected delivery trouble with Sundarlal.',
          thumbnailUrl: 'https://i.ytimg.com/vi/3lAlQ__9XuA/hqdefault.jpg',
          videoId: '3lAlQ__9XuA',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_cid',
      title: 'CID (Crime Investigation Department)',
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
      posterUrl: 'https://i.ytimg.com/vi/FOY67ghyOc0/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/FOY67ghyOc0/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'FOY67ghyOc0',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Case 1: The Abandoned Warehouse Secret',
          hindiTitle: 'केस 1: बंद गोदाम का अनसुलझा राज़',
          duration: '42m 10s',
          description: 'A nighttime break-in leaves Dr. Salunkhe puzzled with rare forensic clues.',
          thumbnailUrl: 'https://i.ytimg.com/vi/FOY67ghyOc0/hqdefault.jpg',
          videoId: 'FOY67ghyOc0',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_crime_patrol',
      title: 'Crime Patrol Satark',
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
      posterUrl: 'https://i.ytimg.com/vi/yMmxzONjYgk/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/yMmxzONjYgk/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'yMmxzONjYgk',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Vanishing Heir',
          hindiTitle: 'एपिसोड 1: लापता उत्तराधिकारी की खोज',
          duration: '43m 15s',
          description: 'A wealthy family reports their only son missing under mysterious financial debts.',
          thumbnailUrl: 'https://i.ytimg.com/vi/yMmxzONjYgk/hqdefault.jpg',
          videoId: 'yMmxzONjYgk',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_bhabhi_ji',
      title: 'Bhabhi Ji Ghar Par Hain',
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
      posterUrl: 'https://i.ytimg.com/vi/1vb5eXZGNMY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/1vb5eXZGNMY/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '1vb5eXZGNMY',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Vibhuti Narayan London Business',
          hindiTitle: 'एपिसोड 1: विभूति का नया लंदन बिजनेस प्लान',
          duration: '22m 05s',
          description: 'Vibhuti decides to impress Angoori Bhabhi by launching an export-import trade company.',
          thumbnailUrl: 'https://i.ytimg.com/vi/1vb5eXZGNMY/hqdefault.jpg',
          videoId: '1vb5eXZGNMY',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'web_panchayat_3',
      title: 'Panchayat Season 3',
      hindiTitle: 'पंचायत सीज़न 3 - फुलेरा ग्राम पंचायत',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'वेब सीरीज़',
      language: 'Hindi',
      tagline: 'फुलेरा गांव की राजनीति, प्रधानी और प्रहलाद चाचा का संघर्ष',
      description: 'Abhishek Tripathi navigates the complex, hilarious village politics of Phulera alongside Pradhan ji, Prahlad, and Vikas as the village gears up for Vidhayak elections.',
      cast: 'Jitendra Kumar, Neena Gupta, Raghubir Yadav, Faisal Malik, Chandan Roy',
      director: 'Deepak Kumar Mishra',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'Season 3 • 8 Episodes',
      quality: '1080p Full HD',
      posterUrl: 'https://i.ytimg.com/vi/aNcYFjB40qQ/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/aNcYFjB40qQ/hqdefault.jpg',
      providerName: 'MSIXA Premium',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'aNcYFjB40qQ',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Rangbaazi',
          hindiTitle: 'एपिसोड 1: रंगबाज़ी - सचिव जी की वापसी',
          duration: '38m 20s',
          description: 'Sachiv ji returns to Phulera as tension brews between the Pradhan camp and Vidhayak Chandrakishore.',
          thumbnailUrl: 'https://i.ytimg.com/vi/aNcYFjB40qQ/hqdefault.jpg',
          videoId: 'aNcYFjB40qQ',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'web_mirzapur_3',
      title: 'Mirzapur Season 3',
      hindiTitle: 'मिर्जापुर सीज़न 3 - पूर्वांचल की गद्दी',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'क्राइम थ्रिलर',
      language: 'Hindi',
      tagline: 'गद्दी के लिए खूनी खेल... भौकाल फिर शुरू',
      description: 'With Munna Tripathi gone, Guddu Pandit and Golu take charge of the Purvanchal underworld while Kaleen Bhaiya plots a vengeful return.',
      cast: 'Pankaj Tripathi, Ali Fazal, Shweta Tripathi, Vijay Varma, Rasika Dugal',
      director: 'Gurmmeet Singh, Anand Iyer',
      ageRating: 'A 18+',
      releaseYear: '2024',
      durationOrSeasons: 'Season 3 • 10 Episodes',
      quality: '1080p Full HD',
      posterUrl: 'https://i.ytimg.com/vi/33o3s4Vs4Sw/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/33o3s4Vs4Sw/hqdefault.jpg',
      providerName: 'MSIXA Premium',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '33o3s4Vs4Sw',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Kissa-E-Kafan',
          hindiTitle: 'एपिसोड 1: किस्सा-ए-कफ़न',
          duration: '48m 10s',
          description: 'Guddu declares his supremacy over Mirzapur as rival gangs in West UP challenge his throne.',
          thumbnailUrl: 'https://i.ytimg.com/vi/33o3s4Vs4Sw/hqdefault.jpg',
          videoId: '33o3s4Vs4Sw',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'web_gullak_4',
      title: 'Gullak Season 4',
      hindiTitle: 'गुल्लक सीज़न 4 - मिश्रा परिवार के किस्से',
      category: 'tv_shows',
      subCategory: 'serials',
      categoryLabel: 'पारिवारिक कॉमेडी',
      language: 'Hindi',
      tagline: 'यह कहानियां नहीं, किस्से हैं... मिडल क्लास परिवार का प्यार',
      description: 'Santosh, Shanti, Annu, and Aman Mishra tackle everyday middle-class hurdles with nostalgia, wit, and heartwarming family bond.',
      cast: 'Jameel Khan, Geetanjali Kulkarni, Vaibhav Raj Gupta, Harsh Mayar',
      director: 'Shreyansh Pandey',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'Season 4 • 5 Episodes',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/MT4_3UJdSUs/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/MT4_3UJdSUs/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'MT4_3UJdSUs',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Kissa Naye Zamane Ka',
          hindiTitle: 'एपिसोड 1: किस्सा नए ज़माने का',
          duration: '32m 15s',
          description: 'Aman encounters modern career expectations while Annu strives to settle the family financial burden.',
          thumbnailUrl: 'https://i.ytimg.com/vi/MT4_3UJdSUs/hqdefault.jpg',
          videoId: 'MT4_3UJdSUs',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_mann_sundar',
      title: 'Mann Sundar (Dangal TV)',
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
      posterUrl: 'https://i.ytimg.com/vi/B-2spBcSNyU/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/B-2spBcSNyU/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'B-2spBcSNyU',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Ruchita Ki Nayi Shuruat',
          hindiTitle: 'एपिसोड 1: रुचिता की नई शुरुआत',
          duration: '22m 14s',
          description: 'Ruchita faces her family’s expectations with quiet grace and optimism.',
          thumbnailUrl: 'https://i.ytimg.com/vi/B-2spBcSNyU/hqdefault.jpg',
          videoId: 'B-2spBcSNyU',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'show_nath',
      title: 'Nath Zewar Ya Zanjeer',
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
      posterUrl: 'https://i.ytimg.com/vi/iSNV8bNrgaM/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/iSNV8bNrgaM/hqdefault.jpg',
      providerName: 'MSIXA Series',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'iSNV8bNrgaM',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Mahua Ki Chunauti',
          hindiTitle: 'एपिसोड 1: महुआ की चुनौती',
          duration: '21m 40s',
          description: 'Mahua stands firm against local village pressure, protecting her self-respect.',
          thumbnailUrl: 'https://i.ytimg.com/vi/iSNV8bNrgaM/hqdefault.jpg',
          videoId: 'iSNV8bNrgaM',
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
      ],
    ),
    EntertainmentTitle(
      id: 'series_kota_factory',
      title: 'Kota Factory (Jeetu Bhaiya)',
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
      title: 'Dhindora (Bhuvan Bam)',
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
      id: 'movie_fighter_2024',
      title: 'Fighter (Air Force Action)',
      hindiTitle: 'फाइटर - एयर स्ट्राइक ब्लॉकबस्टर',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'Duniya mein mil jayenge aashiq kayi... Vatan se haseen sanam nahi hota',
      description: 'Top Indian Air Force aviators come together to form an elite team called Air Dragons to protect the nation after a deadly terror attack.',
      cast: 'Hrithik Roshan, Deepika Padukone, Anil Kapoor, Karan Singh Grover',
      director: 'Siddharth Anand',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '2h 46m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/6amIq_mP4xM/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/6amIq_mP4xM/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '6amIq_mP4xM',
    ),
    EntertainmentTitle(
      id: 'movie_dunki_2024',
      title: 'Dunki (Comedy Drama)',
      hindiTitle: 'डंकी - सपनों का सफ़र',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'कॉमेडी ड्रामा',
      language: 'Hindi',
      tagline: 'A heartwarming journey of friendship, love, and home',
      description: 'Four friends from a quaint village in Punjab dream of going to England. When legal avenues fail, an ex-soldier helps them take the donkey flight route.',
      cast: 'Shah Rukh Khan, Taapsee Pannu, Boman Irani, Vicky Kaushal',
      director: 'Rajkumar Hirani',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '2h 41m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/ACKQDAlAfFE/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/ACKQDAlAfFE/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'ACKQDAlAfFE',
    ),
    EntertainmentTitle(
      id: 'movie_salaar_2024',
      title: 'Salaar (Violent Action Saga)',
      hindiTitle: 'सालार: सीज़फायर - धमाकेदार एक्शन',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'A bond of brotherhood tested against an empire of bloodshed',
      description: 'In the ruthless city-state of Khansaar, a prince turns to his childhood friend Deva to claim the throne amidst betrayal and war.',
      cast: 'Prabhas, Prithviraj Sukumaran, Shruti Haasan, Jagapathi Babu',
      director: 'Prashanth Neel',
      ageRating: 'A',
      releaseYear: '2024',
      durationOrSeasons: '2h 55m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/bUR_FKt7Iso/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/bUR_FKt7Iso/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'bUR_FKt7Iso',
    ),
    EntertainmentTitle(
      id: 'movie_kalki_2024',
      title: 'Kalki 2898 AD (Sci-Fi Epic)',
      hindiTitle: 'कल्कि 2898 एडी - महाकाव्य साइंस फिक्शन',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'साइंस फिक्शन एक्शन',
      language: 'Hindi',
      tagline: 'The future awakens the ancient prophecy of the 10th avatar',
      description: 'In the post-apocalyptic city of Kasi, an immortal protector Ashwatthama rises to defend SUM-80 and her unborn child against Supreme Yaskin.',
      cast: 'Prabhas, Amitabh Bachchan, Kamal Haasan, Deepika Padukone',
      director: 'Nag Ashwin',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '3h 01m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/kQDd1AhGIHk/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/kQDd1AhGIHk/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'kQDd1AhGIHk',
    ),
    EntertainmentTitle(
      id: 'movie_hanuman_2024',
      title: 'Hanu-Man (Superhit Superhero)',
      hindiTitle: 'हनु-मैन - महाबली हनुमान शक्ति',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'सुपरहीरो भक्ति एक्शन',
      language: 'Hindi',
      tagline: 'An ordinary villager gets the celestial powers of Lord Hanuman',
      description: 'In the village of Anjanadri, a petty thief Hanumanthu discovers a mythical solar gem that grants him the infinite strength of Lord Hanuman.',
      cast: 'Teja Sajja, Amritha Aiyer, Varalaxmi Sarathkumar, Vinay Rai',
      director: 'Prasanth Varma',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '2h 38m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/MKqJBhOgapM/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/MKqJBhOgapM/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'MKqJBhOgapM',
    ),
    EntertainmentTitle(
      id: 'movie_shaitaan_2024',
      title: 'Shaitaan (Supernatural Thriller)',
      hindiTitle: 'शैतान - रहस्यमयी वशीकरण थ्रिलर',
      category: 'movies',
      subCategory: 'thriller',
      categoryLabel: 'सस्पेंस थ्रिलर',
      language: 'Hindi',
      tagline: 'A family fight against pure evil to save their daughter',
      description: 'A weekend retreat turns into a nightmare when an uninvited guest uses black magic and hypnosis to control a teenage daughter.',
      cast: 'Ajay Devgn, R. Madhavan, Jyotika, Janki Bodiwala',
      director: 'Vikas Bahl',
      ageRating: 'U/A 16+',
      releaseYear: '2024',
      durationOrSeasons: '2h 12m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/Yxe-mIVIwM4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Yxe-mIVIwM4/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Yxe-mIVIwM4',
    ),
    EntertainmentTitle(
      id: 'movie_tbmaej_2024',
      title: 'Teri Baaton Mein Aisa Uljha Jiya',
      hindiTitle: 'तेरी बातों में ऐसा उलझा जिया - रोमांटिक कॉमेडी',
      category: 'movies',
      subCategory: 'romance',
      categoryLabel: 'रोमांटिक कॉमेडी',
      language: 'Hindi',
      tagline: 'An impossible love story between a robotics engineer and an AI robot',
      description: 'Aryan meets Sifra during an assignment in the US and falls deeply in love, only to discover that she is a humanoid robot.',
      cast: 'Shahid Kapoor, Kriti Sanon, Dharmendra, Dimple Kapadia',
      director: 'Amit Joshi, Aradhana Sah',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '2h 23m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/w_N6d4ec79c/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/w_N6d4ec79c/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'w_N6d4ec79c',
    ),
    EntertainmentTitle(
      id: 'movie_kantara',
      title: 'Kantara (Action Blockbuster)',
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
      posterUrl: 'https://i.ytimg.com/vi/6oKFao0aISA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/6oKFao0aISA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '6oKFao0aISA',
    ),
    EntertainmentTitle(
      id: 'movie_vikram_vedha',
      title: 'Vikram Vedha (Action Thriller)',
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
      posterUrl: 'https://i.ytimg.com/vi/GW0agAvqQSo/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/GW0agAvqQSo/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'GW0agAvqQSo',
    ),
    EntertainmentTitle(
      id: 'movie_major',
      title: 'Major Saab (Action Blockbuster)',
      hindiTitle: 'मेजर साब - अमिताभ बच्चन व अजय देवगन',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन देशभक्ति',
      language: 'Hindi',
      tagline: 'देश की रक्षा और आत्मसम्मान की धमाकेदार कहानी',
      description: 'Major Jasbir Singh Rana trains young cadets at an Indian military academy while confronting a ruthless criminal syndicate.',
      cast: 'Amitabh Bachchan, Ajay Devgn, Sonali Bendre, Nafisa Ali',
      director: 'Tinnu Anand',
      ageRating: 'U/A 13+',
      releaseYear: '1998',
      durationOrSeasons: '2h 22m Full HD',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/vFVYviT3MWA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/vFVYviT3MWA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'vFVYviT3MWA',
    ),
    EntertainmentTitle(
      id: 'movie_singham_returns',
      title: 'Singham Returns (Cop Action)',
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
      posterUrl: 'https://i.ytimg.com/vi/JtRBRHIiDdg/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JtRBRHIiDdg/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JtRBRHIiDdg',
    ),
    EntertainmentTitle(
      id: 'movie_karan_arjun',
      title: 'Karan Arjun (Action Classic)',
      hindiTitle: 'करण अर्जुन - मेरे करण अर्जुन आएंगे!',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'रिवेंज एक्शन',
      language: 'Hindi',
      tagline: 'मेरे करण अर्जुन आएंगे — धरती का सीना फाड़ के आएंगे!',
      description: 'Two devoted brothers murdered by their treacherous uncle reincarnate to avenge their family and reunite with their mother.',
      cast: 'Salman Khan, Shah Rukh Khan, Kajol, Amrish Puri, Rakhee',
      director: 'Rakesh Roshan',
      ageRating: 'U/A 13+',
      releaseYear: '1995',
      durationOrSeasons: '2h 07m Full HD',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/Bn3Y3Y-RSME/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Bn3Y3Y-RSME/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Bn3Y3Y-RSME',
    ),

    // --- South Hindi Dubbed Blockbusters ---
    EntertainmentTitle(
      id: 'movie_kgf_chapter_1',
      title: 'KGF Chapter 1 (South Hindi Dubbed)',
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
      posterUrl: 'https://i.ytimg.com/vi/gKizDojsdvs/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/gKizDojsdvs/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'gKizDojsdvs',
    ),
    EntertainmentTitle(
      id: 'movie_pushpa',
      title: 'Pushpa: The Rise (South Hindi Dubbed)',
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
      posterUrl: 'https://i.ytimg.com/vi/BkESPHFPCJw/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/BkESPHFPCJw/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'BkESPHFPCJw',
    ),
    EntertainmentTitle(
      id: 'movie_sarileru_neekevvaru',
      title: 'Sarileru Neekevvaru (South Hindi Dubbed)',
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
      posterUrl: 'https://i.ytimg.com/vi/x6q9whfRWpk/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/x6q9whfRWpk/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'x6q9whfRWpk',
    ),
    EntertainmentTitle(
      id: 'movie_ala_vaikunthapurramuloo',
      title: 'Ala Vaikunthapurramuloo (South Hindi Dubbed)',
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
      posterUrl: 'https://i.ytimg.com/vi/BtnC1sA2NOU/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/BtnC1sA2NOU/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'BtnC1sA2NOU',
    ),
    EntertainmentTitle(
      id: 'movie_master',
      title: 'Master (South Hindi Dubbed)',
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
      posterUrl: 'https://i.ytimg.com/vi/JrzK_jJsXho/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JrzK_jJsXho/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JrzK_jJsXho',
    ),

    // --- Comedy & Family ---
    EntertainmentTitle(
      id: 'movie_phir_hera_pheri',
      title: 'Phir Hera Pheri (Comedy Blockbuster)',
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
      durationOrSeasons: '2h 30m Full HD',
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
      title: 'Welcome (Superhit Comedy)',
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
      durationOrSeasons: '2h 30m Full HD',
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
      title: 'Dhamaal (Comedy Blockbuster)',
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
      durationOrSeasons: '2h 16m Full HD',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/LKNHVDPKy7g/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'LKNHVDPKy7g',
    ),
    EntertainmentTitle(
      id: 'movie_bhagam_bhag',
      title: 'Bhagam Bhag (Comedy Blockbuster)',
      hindiTitle: 'भागम भाग - अक्षय व गोविंदा कॉमेडी',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'क्लासिक कॉमेडी',
      language: 'Hindi',
      tagline: 'लंदन में थियेटर ग्रुप और मर्डर मिस्ट्री की सबसे बड़ी कॉमेडी!',
      description: 'Two goofy theatre actors find themselves entangled in an international murder mystery and mistaken identity chaos in London.',
      cast: 'Akshay Kumar, Govinda, Paresh Rawal, Lara Dutta, Rajpal Yadav',
      director: 'Priyadarshan',
      ageRating: 'U',
      releaseYear: '2006',
      durationOrSeasons: '2h 38m Full HD',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/zloKjQXmwhE/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/zloKjQXmwhE/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'zloKjQXmwhE',
    ),
    EntertainmentTitle(
      id: 'movie_chup_chup_ke',
      title: 'Chup Chup Ke (Family Comedy)',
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
      durationOrSeasons: '2h 37m Full HD',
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
      title: 'Jab We Met (Romantic Blockbuster)',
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
      durationOrSeasons: '2h 18m 4K Full Movie',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/MLkn9ED_Ay8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/MLkn9ED_Ay8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'MLkn9ED_Ay8',
    ),
    EntertainmentTitle(
      id: 'movie_vivah',
      title: 'Vivah (Family Romance)',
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
      posterUrl: 'https://i.ytimg.com/vi/JKsmzHl7dUw/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/JKsmzHl7dUw/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'JKsmzHl7dUw',
    ),
    EntertainmentTitle(
      id: 'movie_hungama',
      title: 'Hungama (Comedy Romance)',
      hindiTitle: 'हंगामा - फुल कॉमेडी व रोमांस मूवी',
      category: 'movies',
      subCategory: 'romance',
      categoryLabel: 'कॉमेडी रोमांस',
      language: 'Hindi',
      tagline: 'गलतफहमी और हंसी का सबसे बड़ा हंगामा!',
      description: 'A young woman pretending to be married to a struggling bachelor triggers a hilarious chain of misunderstandings with a millionaire family.',
      cast: 'Akshaye Khanna, Aftab Shivdasani, Rimi Sen, Paresh Rawal, Rajpal Yadav',
      director: 'Priyadarshan',
      ageRating: 'U',
      releaseYear: '2003',
      durationOrSeasons: '2h 26m Full HD',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/55sUfITkuVY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/55sUfITkuVY/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '55sUfITkuVY',
    ),

    // --- Crime, Suspense & Thrillers ---
    EntertainmentTitle(
      id: 'movie_drishyam',
      title: 'Drishyam (Suspense Thriller)',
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
      durationOrSeasons: '2h 37m 4K Full Movie',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/Yj6e4QuXKG8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Yj6e4QuXKG8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Yj6e4QuXKG8',
    ),
    EntertainmentTitle(
      id: 'movie_special_26',
      title: 'Special 26 (Heist Crime Thriller)',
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
      posterUrl: 'https://i.ytimg.com/vi/ZKU1A2xc8JY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/ZKU1A2xc8JY/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'ZKU1A2xc8JY',
    ),
    EntertainmentTitle(
      id: 'movie_kahaani',
      title: 'Kahaani (Mystery Thriller)',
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
      posterUrl: 'https://i.ytimg.com/vi/WWBhfdaRfro/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/WWBhfdaRfro/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'WWBhfdaRfro',
    ),

    // ----------------------------------------------------
    // 4. 24x7 LIVE TV CHANNELS (Verified In-App Live Streams)
    // ----------------------------------------------------
    // --- Live Movie Channels (100% Authentic Title, Logo & Broadcast Stream) ---
    EntertainmentTitle(
      id: 'live_anmol_cinema_hd',
      title: 'Anmol Cinema HD',
      hindiTitle: 'Anmol Cinema HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Superhit Bollywood Movies & Family Blockbusters 24x7',
      description: '24x7 non-stop Hindi and South Indian blockbuster movies in HD from Zee Anmol Cinema.',
      cast: 'Bollywood & South Superstars',
      director: 'Zee Entertainment',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://dtil.tmsimg.com/assets/GNLZZGG00260YG8.png?lock=720x540',
      bannerUrl: 'https://dtil.tmsimg.com/assets/GNLZZGG00260YG8.png?lock=720x540',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'http://103.175.73.12:8080/live/271/271_0.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '94.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_maha_movie_hd',
      title: 'Maha Movie HD',
      hindiTitle: 'Maha Movie HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Non-Stop Hindi Action & Entertainment Movies 24x7',
      description: '24x7 broadcast of Hindi blockbuster movies, action hits, and family cinema.',
      cast: 'Bollywood Superstars',
      director: 'Maha Movie Network',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Maha_Movies.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Maha_Movies.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://fta.ektv.in/live/48/48_0.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '76.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_colors_cineplex_hd',
      title: 'Colors Cineplex HD',
      hindiTitle: 'Colors Cineplex HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Jeena Isi Ka Naam Hai - Superhit Hindi Cinema 24x7',
      description: '24x7 non-stop Bollywood blockbusters and South Hindi dubbed cinema from Viacom18 Colors Cineplex.',
      cast: 'Bollywood Superstars',
      director: 'Viacom18 Media',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_COLORS_CINEPLEX_HD/images/LOGO_HD/image.png',
      bannerUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_COLORS_CINEPLEX_HD/images/LOGO_HD/image.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d1rc86nwwc9fag.cloudfront.net/260723/smil:rishteycineplexukdev.smil/chunklist_b1928000.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '88.6K Watching',
    ),
    EntertainmentTitle(
      id: 'live_goldmines_action',
      title: 'Goldmines Action HD',
      hindiTitle: 'Goldmines Action HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Bollywood & South Blockbusters 24x7',
      description: '24x7 non-stop Hindi and South Indian blockbuster movies in Full HD from Goldmines Telefilms.',
      cast: 'South & Bollywood Superstars',
      director: 'Goldmines Telefilms',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_GOLDMINES/images/LOGO_HD/image.png',
      bannerUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_GOLDMINES/images/LOGO_HD/image.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt03.tangotv.in/Dsly5z3HGOLDMINESACTION/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '85.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_goldmines_bollywood',
      title: 'Goldmines Bollywood HD',
      hindiTitle: 'Goldmines Bollywood HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Bollywood Superhit Blockbuster Movies 24x7',
      description: '24x7 non-stop Bollywood blockbuster cinema and action releases in Full HD.',
      cast: 'Bollywood Superstars',
      director: 'Goldmines Telefilms',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.imgur.com/6mNQ9mM.png',
      bannerUrl: 'https://i.imgur.com/6mNQ9mM.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt03.tangotv.in/Dsly5z3HGOLDMINESBOLLYWOOD/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '72.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_goldmines_movies',
      title: 'Goldmines Movies HD',
      hindiTitle: 'Goldmines Movies HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'South Indian Dubbed Action & Thriller Hits 24x7',
      description: 'Goldmines Movies live 24x7 broadcast of superhit South Indian Hindi dubbed cinema.',
      cast: 'South Superstars',
      director: 'Goldmines Telefilms',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://dvdh7g0f0hwck.cloudfront.net/assets/images/channel/GoldminesMovies_Transparent_9b7db248-999e-4200-a459-6cc594650f3d.png',
      bannerUrl: 'https://dvdh7g0f0hwck.cloudfront.net/assets/images/channel/GoldminesMovies_Transparent_9b7db248-999e-4200-a459-6cc594650f3d.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt04.tangotv.in/m18aqlK4GOLDMINEMOVIES/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '69.3K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zee_classic_hd',
      title: 'Zee Cine Classic HD',
      hindiTitle: 'Zee Cine Classic HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Evergreen Hindi Classic Movies & Superhits 24x7',
      description: '24x7 ultimate destination for Bollywood classic movies, evergreen hits, and golden era cinema.',
      cast: 'Top Classic Cinema Stars',
      director: 'Zee Entertainment Enterprises',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://d3bd0tgyk368z1.cloudfront.net/zeelg/LG%20logo%20artwork/400x200/zcinecla.png',
      bannerUrl: 'https://d3bd0tgyk368z1.cloudfront.net/zeelg/LG%20logo%20artwork/400x200/zcinecla.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg00862-amg00862c8-amgplt0173.playout.now3.amagi.tv/playlist/amg00862-amg00862c8-amgplt0173/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '79.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zee_south_flix',
      title: 'Zee South Flix HD',
      hindiTitle: 'Zee South Flix HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: '24x7 South Indian Blockbuster Cinema in Hindi',
      description: '24x7 high-octane South Indian Hindi dubbed action and thriller movies direct from Zee Entertainment.',
      cast: 'Top South Indian Stars',
      director: 'Zee Entertainment Enterprises',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://d3bd0tgyk368z1.cloudfront.net/zeelg/LG%20logo%20artwork/400x200/zsouthflix.png',
      bannerUrl: 'https://d3bd0tgyk368z1.cloudfront.net/zeelg/LG%20logo%20artwork/400x200/zsouthflix.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg00862-amg00862c9-amgplt0173.playout.now3.amagi.tv/playlist/amg00862-amg00862c9-amgplt0173/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '66.7K Watching',
    ),
    EntertainmentTitle(
      id: 'live_b4u_movies_hd',
      title: 'B4U Movies HD',
      hindiTitle: 'B4U Movies HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Bollywood Superhit Blockbuster Movies 24x7',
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
      streamUrl: 'https://cdn.pishow.tv/ott/live/419/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '58.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_b4u_kadak_hd',
      title: 'B4U Kadak HD',
      hindiTitle: 'B4U Kadak HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'South Indian Action & Hindi Blockbusters',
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
      streamUrl: 'https://cdn.pishow.tv/ott/live/227/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '46.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_dangal_2_hd',
      title: 'Dangal 2 HD',
      hindiTitle: 'Dangal 2 HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Family Superhit Cinema & Action Movies 24x7',
      description: 'Dangal 2 brings 24x7 non-stop family blockbuster action and comedy movies direct from the Dangal TV network.',
      cast: 'Top Superstars',
      director: 'Enterr10 Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.imgur.com/BEr1r7L.png',
      bannerUrl: 'https://i.imgur.com/BEr1r7L.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://live-dangal2.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '41.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_cinema_tv_hd',
      title: 'Cinema TV India',
      hindiTitle: 'Cinema TV India',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Classic & Evergreen Hindi Cinema 24x7',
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
      viewerCount: '35.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_bhojpuri_cinema_hd',
      title: 'Bhojpuri Cinema HD',
      hindiTitle: 'Bhojpuri Cinema HD',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Live Movies',
      language: 'Hindi',
      tagline: 'Bhojpuri Superhit Movies & Action 24x7',
      description: '24x7 non-stop Bhojpuri cinema, musical blockbusters, and high-energy entertainment.',
      cast: 'Bhojpuri Superstars',
      director: 'Enterr10 Television',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Bhojpuri_Cinema.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Bhojpuri_Cinema.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://live-bhojpuri.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '33.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_shemaroo_filmi_gaane',
      title: 'Shemaroo Filmi Gaane',
      hindiTitle: 'Shemaroo Filmi Gaane',
      category: 'live_tv',
      subCategory: 'movies',
      categoryLabel: 'Movie Music',
      language: 'Hindi',
      tagline: 'Bollywood Superhit Movie Music 24x7',
      description: '24x7 non-stop classic and trending Bollywood movie song tracks, musical stories, and star specials.',
      cast: 'Legendary Singers',
      director: 'Shemaroo Entertainment',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.imgur.com/2yOij1b.png',
      bannerUrl: 'https://i.imgur.com/2yOij1b.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://prod-runn.cdn.runn.tv/shemaroo/stream/smrfgn/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '28.4K Watching',
    ),

    // --- Live Entertainment Serials & Shows Channels ---
    EntertainmentTitle(
      id: 'live_star_plus_hd',
      title: 'Star Plus HD',
      hindiTitle: 'Star Plus HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Anupamaa, Ghum Hai Kisikey Pyaar Meiin & Top Serials 24x7',
      description: 'India No.1 general entertainment channel with flagship daily serials, drama series, and iconic family shows.',
      cast: 'Rupali Ganguly, Gaurav Khanna, Star Plus Stars',
      director: 'Disney Star',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Plus_HD.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Star_Plus_HD.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d1rc86nwwc9fag.cloudfront.net/260723/starplusuk_2500/chunks.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '92.6K Watching',
    ),
    EntertainmentTitle(
      id: 'live_colors_tv_hd',
      title: 'Colors TV HD',
      hindiTitle: 'Colors TV HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Bigg Boss, Khatron Ke Khiladi & Top Hindi Serials 24x7',
      description: '24x7 flagship Hindi family entertainment channel featuring daily serials, reality shows, and dramas.',
      cast: 'Colors TV Stars',
      director: 'Viacom18 Media',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://i.imgur.com/M8uCJ0D.png',
      bannerUrl: 'https://i.imgur.com/M8uCJ0D.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://raw.githubusercontent.com/amazeyourself/adaptive-streams/refs/heads/main/streams/sg/YuppTV/ColorsAPAC.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '84.9K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zb_cartoon_hd',
      title: 'ZB Cartoon HD (Kids Animation)',
      hindiTitle: 'ZB Cartoon HD (Kids Animation)',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Animation',
      language: 'Hindi',
      tagline: 'Classic Hindi Cartoons & Animated Adventures 24x7',
      description: 'Non-stop animated cartoons, comedy adventures, and classic kids shows in Full HD.',
      cast: 'Cartoon Stars',
      director: 'ZB Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.imgur.com/BbFNpMr.jpeg',
      bannerUrl: 'https://i.imgur.com/BbFNpMr.jpeg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://server.zillarbarta.com/zbcatun/video.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '64.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_green_gold_tv',
      title: 'Green Gold Kids TV HD',
      hindiTitle: 'Green Gold Kids TV HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Animation',
      language: 'Hindi',
      tagline: 'Chhota Bheem, Mighty Raju & Kids Animated Shows 24x7',
      description: '24x7 non-stop Chhota Bheem, Mighty Raju, and animated adventures in Full HD for children.',
      cast: 'Chhota Bheem, Chutki, Raju',
      director: 'Green Gold Animation',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.ibb.co/TDPsPVkT/Greengoldtv.png',
      bannerUrl: 'https://i.ibb.co/TDPsPVkT/Greengoldtv.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cc-szrmqvu8zkg16.akamaized.net/v1/master/3722c60a815c199d9c0ef36c5b73da68a62b09d1/cc-szrmqvu8zkg16/greengold/stream/grngld/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '58.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_dangal_tv_hd',
      title: 'Dangal TV HD',
      hindiTitle: 'Dangal TV HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Mann Sundar, Nath & India No.1 Daily Serials 24x7',
      description: '24x7 continuous stream of popular Hindi family dramas, mythological sagas, and entertainment shows from Dangal TV network.',
      cast: 'Dangal Stars and Ensemble',
      director: 'Enterr10 Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Dangal.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Dangal.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://live-dangal.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '78.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_shemaroo_tv_hd',
      title: 'Shemaroo TV HD',
      hindiTitle: 'Shemaroo TV HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Popular Family Serials, Crime & Comedy 24x7',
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
      viewerCount: '52.3K Watching',
    ),
    EntertainmentTitle(
      id: 'live_shemaroo_umang_hd',
      title: 'Shemaroo Umang HD',
      hindiTitle: 'Shemaroo Umang HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Romantic & Emotional Daily Soaps 24x7',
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
      viewerCount: '44.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_manoranjan_tv_hd',
      title: 'Manoranjan TV HD',
      hindiTitle: 'Manoranjan TV HD',
      category: 'live_tv',
      subCategory: 'serials',
      categoryLabel: 'Live Serials',
      language: 'Hindi',
      tagline: 'Family Entertainment, Shows & Hindi Movies 24x7',
      description: 'Manoranjan TV brings emotional family dramas, Hindi entertainment, and movies 24 hours a day.',
      cast: 'TV Ensemble',
      director: 'Manoranjan Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_MANORANJAN_TV/images/LOGO_HD/image.png',
      bannerUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_MANORANJAN_TV/images/LOGO_HD/image.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cdn.pishow.tv/ott/live/1013/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '36.2K Watching',
    ),

    // --- Live News Channels ---
    EntertainmentTitle(
      id: 'live_aaj_tak_hd',
      title: 'Aaj Tak HD',
      hindiTitle: 'Aaj Tak HD',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: 'India No.1 News Channel 24x7 Live Broadcast',
      description: '24x7 Non-stop live breaking news, prime time debates, national elections, and ground investigations direct from India Today group.',
      cast: 'Anjana Om Kashyap, Shweta Singh, Chitra Tripathi',
      director: 'India Today Group',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aaj_Tak.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aaj_Tak.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://feeds.intoday.in/aajtak/api/aajtakhd/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '61.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_india_tv_hd',
      title: 'India TV HD',
      hindiTitle: 'India TV HD',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: 'Aap Ki Adalat & Nationwide Live News 24x7',
      description: '24x7 direct live stream of India TV featuring Rajat Sharma’s iconic Aap Ki Adalat, Superfast 200, and comprehensive nationwide reports.',
      cast: 'Rajat Sharma and Senior Editors',
      director: 'Independent News Service',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/India_TV.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/India_TV.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://vg-indiatv-waves.vgcdn.net/vglive-sk-394591/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '52.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_ndtv_india_hd',
      title: 'NDTV India HD',
      hindiTitle: 'NDTV India HD',
      category: 'live_tv',
      subCategory: 'news',
      categoryLabel: 'Live News',
      language: 'Hindi',
      tagline: '24x7 Live National News & In-depth Reporting',
      description: 'NDTV India brings premier 24x7 news bulletins, ground reports, election analysis, and special investigations.',
      cast: 'Senior Editorial Board',
      director: 'NDTV Ltd',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/NDTV_India.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/NDTV_India.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://ndtvindiaelemarchana.akamaized.net/hls/live/2003679/ndtvindia/ndtvindiamaster.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '45.7K Watching',
    ),

    // --- Live Music Channels ---
    EntertainmentTitle(
      id: 'live_b4u_music',
      title: 'B4U Music HD',
      hindiTitle: 'B4U Music HD',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'Latest Bollywood Hits & Chartbusters 24x7',
      description: 'Non-stop top Bollywood music videos, exclusive artist interviews, and party chartbusters 24 hours a day.',
      cast: 'Top Bollywood Artists',
      director: 'B4U Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Music.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/B4U_Music.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cdn.pishow.tv/ott/live/415/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '31.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9xm_music',
      title: '9XM Music HD',
      hindiTitle: '9XM Music HD',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'Non-stop Bollywood Dance Hits & Entertainment 24x7',
      description: 'India favorite Bollywood music channel streaming 24x7 chartbuster songs, animated humor with Bade-Chote, and latest music videos.',
      cast: 'Bade-Chote, Top Singers',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9XM.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9XM.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://wiselp.wiseplayout.com/9XM/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '41.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9x_jalwa',
      title: '9X Jalwa HD',
      hindiTitle: '9X Jalwa HD',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'Timeless Bollywood Retro & Classic Hits 24x7',
      description: 'Timeless classic and retro Hindi melodies from the golden era of Bollywood cinema.',
      cast: 'Golden Era Musicians',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Jalwa.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Jalwa.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://wiselp.wiseplayout.com/9X_Jalwa/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '28.9K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9x_tashan',
      title: '9X Tashan HD',
      hindiTitle: '9X Tashan HD',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'High-Energy Punjabi & Desi Party Beats 24x7',
      description: 'High-energy Punjabi and Bollywood party music tracks non-stop in Full HD.',
      cast: 'Punjabi & Desi Stars',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Tashan.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/9X_Tashan.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://amg01281-9xmediapvtltd-9xtashan-samsungin-xz1sd.amagi.tv/playlist/amg01281-9xmediapvtltd-9xtashan-samsungin/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '29.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_zoom_tv',
      title: 'Zoom TV HD',
      hindiTitle: 'Zoom TV HD',
      category: 'live_tv',
      subCategory: 'music',
      categoryLabel: 'Live Music',
      language: 'Hindi',
      tagline: 'Bollywood Music, Celebrity Buzz & Chartbusters 24x7',
      description: 'Bollywood trending songs, celebrity exclusives, and entertainment buzz 24x7.',
      cast: 'Bollywood Music Stars',
      director: 'Times Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_ZOOM/images/LOGO_HD/image.png',
      bannerUrl: 'https://xstreamcp-assets-msp.streamready.in/assets/LIVETV/LIVECHANNEL/LIVETV_LIVETVCHANNEL_ZOOM/images/LOGO_HD/image.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://dai.google.com/linear/hls/event/JCAm25qkRXiKcK1AJMlvKQ/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '33.7K Watching',
    ),

    // --- Live Bhakti & Devotional Channels ---
    EntertainmentTitle(
      id: 'live_aastha_tv',
      title: 'Aastha TV HD',
      hindiTitle: 'Aastha TV HD',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Sanatan Dharma, Temple Darshan & Spiritual Discourses 24x7',
      description: 'Aastha TV live broadcast with sacred temple darshan, spiritual discourses, and divine bhakti.',
      cast: 'Revered Saints and Acharyas',
      director: 'Vedic Broadcasting',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://aasthaott.akamaized.net/110923/smil:aasthatv.smil/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '54.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_sanskar_tv',
      title: 'Sanskar TV HD',
      hindiTitle: 'Sanskar TV HD',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Shrimad Bhagwat Katha, Satsang & Amritvani 24x7',
      description: 'Sanskar TV live broadcasting Shrimad Bhagwat Katha, daily satsang, and Vedic values.',
      cast: 'Spiritual Gurus and Pravachankars',
      director: 'Sanskar Group',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p Full HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/bc57af15b4df4200af5fa4c1d6ab0a72/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '49.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_aastha_bhajan',
      title: 'Aastha Bhajan HD',
      hindiTitle: 'Aastha Bhajan HD',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: '24x7 Krishna, Ram & Shiv Bhajans & Morning Aartis',
      description: 'Non-stop divine devotional bhajans, kirtans, and morning aartis from Aastha Bhajan.',
      cast: 'Devotional Singers',
      director: 'Vedic Broadcasting',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha_Bhajan.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha_Bhajan.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/218f9e64bdce42369500e93cff50572f/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '35.6K Watching',
    ),
    EntertainmentTitle(
      id: 'live_sadhna_tv',
      title: 'Sadhna TV',
      hindiTitle: 'Sadhna TV',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Spiritual Discourses, Meditation & Holistic Wellness',
      description: 'Sadhna TV brings wellness, meditation, spiritual discourses, and holistic living guidance.',
      cast: 'Spiritual Masters',
      director: 'Sadhna Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '576p SD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sadhna.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sadhna.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt05.tangotv.in/87NeALx2SADHNATV/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '31.1K Watching',
    ),
    EntertainmentTitle(
      id: 'live_jinvani_tv',
      title: 'Jinvani TV',
      hindiTitle: 'Jinvani TV',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Jain Darshan, Tirthankar Vandana & Pravachan 24x7',
      description: 'Jinvani TV live streaming sacred Jain devotional events, rituals, and teachings.',
      cast: 'Jain Acharyas',
      director: 'Jinvani Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Jinvani_TV.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Jinvani_TV.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://cdn.pishow.tv/ott/live/989/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '22.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_vedic_bhakti',
      title: 'Vedic Bhakti Darshan',
      hindiTitle: 'Vedic Bhakti Darshan',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: '24x7 Sacred Vedic Chants & Temple Darshan',
      description: 'Non-stop sacred temple broadcasts and Vedic chants.',
      cast: 'Vedic Priests',
      director: 'Vedic Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Aastha.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://aasthaott.akamaized.net/110923/smil:aasthatv.smil/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '31.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_total_bhakti',
      title: 'Total Bhakti HD',
      hindiTitle: 'Total Bhakti HD',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Devotional Kirtan, Satsang & Darshan 24x7',
      description: 'Total Bhakti live streaming devotional musical programs, sant satsang, and pilgrimage tours.',
      cast: 'Sant Mandali',
      director: 'Total Bhakti Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/bc57af15b4df4200af5fa4c1d6ab0a72/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '26.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_hare_krsna_tv',
      title: 'Hare Krsna TV HD',
      hindiTitle: 'Hare Krsna TV HD',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'ISKCON Darshan, Harinam Sankirtan & Bhagavad Gita 24x7',
      description: '24x7 ISKCON temple live darshan, divine Harinam sankirtan, and Bhagavad Gita discourses.',
      cast: 'ISKCON Devotees',
      director: 'ISKCON Desire Tree',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sanskar.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://d2lk5u59tns74c.cloudfront.net/out/v1/bc57af15b4df4200af5fa4c1d6ab0a72/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '38.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_ishwar_bhakti',
      title: 'Ishwar Bhakti TV',
      hindiTitle: 'Ishwar Bhakti TV',
      category: 'live_tv',
      subCategory: 'devotional',
      categoryLabel: 'Live Devotional',
      language: 'Hindi',
      tagline: 'Daily Vedic Rituals, Mantras & Puja Darshan 24x7',
      description: 'Sacred Vedic mantras, rituals, temple live aartis, and spiritual teachings 24 hours a day.',
      cast: 'Vedic Priests and Scholars',
      director: 'Ishwar Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sadhna.png',
      bannerUrl: 'https://jiotvimages.cdn.jio.com/dare_images/images/Sadhna.png',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.hlsNative,
      streamUrl: 'https://mumt05.tangotv.in/87NeALx2SADHNATV/index.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '27.9K Watching',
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
    EntertainmentTitle(
      id: 'anime_shinchan',
      title: 'Shinchan in Hindi',
      hindiTitle: 'शिनचैन - नोहारा परिवार की मस्ती व कॉमेडी',
      category: 'anime',
      subCategory: 'all',
      categoryLabel: 'Hindi Dubbed Anime',
      language: 'Hindi',
      tagline: 'हंसते-हंसते लोटपोट... शिनचैन की नटखट शरारतें',
      description: 'The hilariously mischievous five-year-old Shinnosuke Nohara keeps his mother Misae and father Hiroshi on their toes with side-splitting daily comedy.',
      cast: 'Shinchan, Misae, Hiroshi, Himawari, Shiro',
      director: 'Mitsuru Hongo',
      ageRating: 'U/A 7+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • ऑल फन एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/uN9BzD-mqb0/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/uN9BzD-mqb0/hqdefault.jpg',
      providerName: 'MSIXA Animation',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'uN9BzD-mqb0',
    ),
    EntertainmentTitle(
      id: 'kids_doraemon',
      title: 'Doraemon in Hindi',
      hindiTitle: 'डोरेमोन - नोबिता और भविष्य के जादुई गैजेट्स',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Kids Anime',
      language: 'Hindi',
      tagline: 'एनीवेयर डोर और नोबिता के जादुई एडवेंचर्स',
      description: 'A robotic cat from the 22nd century travels back in time to assist Nobita Nobi with an endless pocket of futuristic gadgets and whimsical life lessons.',
      cast: 'Doraemon, Nobita, Shizuka, Gian, Suneo',
      director: 'Tsutomu Shibayama',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/Rk9U2afYtdY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Rk9U2afYtdY/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Rk9U2afYtdY',
    ),
    EntertainmentTitle(
      id: 'kids_roll_no_21',
      title: 'Roll No 21 in Hindi',
      hindiTitle: 'रोल नं 21 - क्रिस और कनिष्क की टक्कर',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Kids Action',
      language: 'Hindi',
      tagline: 'मथुरा अनाथालय में मॉडर्न कृष्ण की सुपर ताकत',
      description: 'Kris, a reincarnation of Lord Krishna, protects his schoolmates at Mathura orphanage from the villainous principal Kanishk wicked plots.',
      cast: 'Kris, Kanishk, Dr. J, Pinky, Bablu',
      director: 'Aniket Shirke',
      ageRating: 'U',
      releaseYear: '2023',
      durationOrSeasons: 'सीज़न 1 • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/1n1qn4QcZSY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/1n1qn4QcZSY/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '1n1qn4QcZSY',
    ),
    EntertainmentTitle(
      id: 'kids_shiva',
      title: 'Shiva Super Boy in Hindi',
      hindiTitle: 'शिवा - सुपर साइकिल और अदम्य साहस',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Kids Action',
      language: 'Hindi',
      tagline: 'मेरा नाम शिवा है... अन्याय के खिलाफ जंग!',
      description: 'Shiva, a brave young boy living in the futuristic city of Vedas, uses his high-tech supersonic cycle and martial arts to bust dangerous crime rings.',
      cast: 'Shiva, Lattu Singh, Reva, Inspector Laddoo Singh',
      director: 'Cosmos-Maya',
      ageRating: 'U',
      releaseYear: '2023',
      durationOrSeasons: '1h 28m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/p3AjvObrkyY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/p3AjvObrkyY/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'p3AjvObrkyY',
    ),
    EntertainmentTitle(
      id: 'kids_krishna_balram',
      title: 'Krishna Balram Adventures',
      hindiTitle: 'कृष्ण बलराम - कालिया नाग व बकासुर वध',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Mythological Kids',
      language: 'Hindi',
      tagline: 'वृंदावन की पावन गलियों में दो भाइयों की शक्ति',
      description: 'The thrilling childhood adventures of brother duo Krishna and Balram as they defeat wicked demons sent by Kansa to disturb the peace of Gokul.',
      cast: 'Krishna, Balram, Radha, Udho',
      director: 'Rajiv Chilaka',
      ageRating: 'U',
      releaseYear: '2023',
      durationOrSeasons: '1h 32m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/hm3TNLk_fGs/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/hm3TNLk_fGs/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'hm3TNLk_fGs',
    ),
    EntertainmentTitle(
      id: 'anime_naruto',
      title: 'Naruto in Hindi',
      hindiTitle: 'नारूटो - होकागे बनने का संकल्प (हिंदी डब)',
      category: 'anime',
      subCategory: 'all',
      categoryLabel: 'Shonen Anime',
      language: 'Hindi',
      tagline: 'बिलीव इट! एक अकेले लड़के का महान योद्धा बनने का सफर',
      description: 'Naruto Uzumaki, an ostracized orphan boy harboring a nine-tailed beast within him, vows to earn the respect of his village by becoming the greatest Hokage.',
      cast: 'Naruto Uzumaki, Sasuke Uchiha, Sakura Haruno, Kakashi Hatake',
      director: 'Hayato Date',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'सीज़न 1 • हिंदी डब',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/UUaSb93Ery4/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/UUaSb93Ery4/hqdefault.jpg',
      providerName: 'MSIXA Anime',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'UUaSb93Ery4',
    ),
    EntertainmentTitle(
      id: 'anime_dragon_ball_z',
      title: 'Dragon Ball Z in Hindi',
      hindiTitle: 'ड्रैगन बॉल ज़ेड - काइओकेन व सुपर सैयान गाथा',
      category: 'anime',
      subCategory: 'all',
      categoryLabel: 'Action Anime',
      language: 'Hindi',
      tagline: 'कामेहामेहा! पृथ्वी की रक्षा में गोकू और वेजीटा',
      description: 'Goku and the Z Fighters defend Earth against powerful extraterrestrial warriors, tyrannical alien conqueror Frieza, and ancient cosmic threats.',
      cast: 'Son Goku, Vegeta, Piccolo, Gohan, Krillin',
      director: 'Daisuke Nishio',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: 'सुपर सैयान सागा • हिंदी डब',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/UFeBh_nfZpY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/UFeBh_nfZpY/hqdefault.jpg',
      providerName: 'MSIXA Anime',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'UFeBh_nfZpY',
    ),
    EntertainmentTitle(
      id: 'anime_pokemon',
      title: 'Pokemon in Hindi',
      hindiTitle: 'पोकेमॉन - ऐश केचम और पिकाचु का रोमांच',
      category: 'anime',
      subCategory: 'all',
      categoryLabel: 'Adventure Anime',
      language: 'Hindi',
      tagline: 'गोटा कैच एम ऑल! पोकेमॉन मास्टर बनने की राह',
      description: 'Ten-year-old Ash Ketchum sets out from Pallet Town with his fiery companion Pikachu to explore the world, challenge gym leaders, and become a Pokémon Master.',
      cast: 'Ash Ketchum, Pikachu, Misty, Brock, Team Rocket',
      director: 'Kunihiko Yuyama',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'इंडीगो लीग • हिंदी डब',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/qvMitRMiczs/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/qvMitRMiczs/hqdefault.jpg',
      providerName: 'MSIXA Anime',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'qvMitRMiczs',
    ),
    EntertainmentTitle(
      id: 'kids_ben_10',
      title: 'Ben 10 in Hindi',
      hindiTitle: 'बेन 10 - 10 एलियंस की जादुई घड़ी',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Kids Sci-Fi',
      language: 'Hindi',
      tagline: 'इट्स हीरो टाइम! बेन टेनिसन का एलियन सफर',
      description: 'During a summer road trip with his Grandpa Max and cousin Gwen, 10-year-old Ben finds the Omnitrix watch that allows him to transform into 10 alien heroes.',
      cast: 'Ben Tennyson, Gwen, Grandpa Max, Vilgax',
      director: 'Man of Action',
      ageRating: 'U',
      releaseYear: '2023',
      durationOrSeasons: 'सीज़न 1 • हिंदी डब',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/PxDTfWDskj8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/PxDTfWDskj8/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'PxDTfWDskj8',
    ),
    EntertainmentTitle(
      id: 'kids_oggy',
      title: 'Oggy and the Cockroaches',
      hindiTitle: 'ऑगी और तीन कॉकरोच - हिंदी फनी वॉइस डब',
      category: 'kids',
      subCategory: 'all',
      categoryLabel: 'Slapstick Comedy',
      language: 'Hindi',
      tagline: 'ऑगी, जैक और तीन नटखट कॉकरोचों की लोटपोट धमाचौकड़ी',
      description: 'Lazy blue cat Oggy just wants to watch TV, but pesky cockroaches Joey, Dee Dee, and Marky wreak total havoc with iconic Bollywood mimicry dubbing.',
      cast: 'Oggy, Jack, Joey, Dee Dee, Marky, Bob',
      director: 'Olivier Jean-Marie',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'सुपरहिट कॉमेडी एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/5tDtnFq6ldA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/5tDtnFq6ldA/hqdefault.jpg',
      providerName: 'MSIXA Kids',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '5tDtnFq6ldA',
    ),

    // ----------------------------------------------------
    // 6. DEVOTIONAL & BHAKTI DARSHAN (संपूर्ण रामायण, महाभारत, श्री कृष्ण व चालीसा)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'devo_ramayan',
      title: 'Sampoorna Ramayan',
      hindiTitle: 'रामानंद सागर - संपूर्ण रामायण महाकाव्य',
      category: 'devotional',
      subCategory: 'ramayan',
      categoryLabel: 'पौराणिक महाकाव्य',
      language: 'Hindi',
      tagline: 'मर्यादा पुरुषोत्तम भगवान श्री राम की पावन अमर कथा',
      description: 'The monumental television masterpiece by Ramanand Sagar chronicling the sacred life, virtues, and triumph of Lord Rama over evil forces.',
      cast: 'Arun Govil, Deepika Chikhalia, Sunil Lahri, Arvind Trivedi, Dara Singh',
      director: 'Ramanand Sagar',
      ageRating: 'U',
      releaseYear: '1987',
      durationOrSeasons: 'संपूर्ण 78 प्रसंग • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/RG3Hqth0Eus/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/RG3Hqth0Eus/hqdefault.jpg',
      providerName: 'MSIXA Bhakti',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'RG3Hqth0Eus',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Shri Ram Janam Mahotsav',
          hindiTitle: 'एपिसोड 1: श्री राम जन्म महोत्सव व बाल लीला',
          duration: '42m 15s',
          description: 'Ayodhya rejoices in divine celebrations as King Dasharatha is blessed with four divine sons.',
          thumbnailUrl: 'https://i.ytimg.com/vi/RG3Hqth0Eus/hqdefault.jpg',
          videoId: 'RG3Hqth0Eus',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Vishwamitra Aagman va Tadka Vadh',
          hindiTitle: 'एपिसोड 2: महर्षि विश्वामित्र आगमन व ताड़का वध',
          duration: '44m 30s',
          description: 'Rishi Vishwamitra requests Rama and Lakshmana to protect his sacred yajna from demons.',
          thumbnailUrl: 'https://i.ytimg.com/vi/h8TcpbMra3Y/hqdefault.jpg',
          videoId: 'h8TcpbMra3Y',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Sita Swayamvar va Dhanush Bhang',
          hindiTitle: 'एपिसोड 3: जनकपुर में सीता स्वयंवर व शिव धनुष भंग',
          duration: '45m 10s',
          description: 'Lord Rama strings the sacred Pinaka bow in Mithila, winning the hand of Princess Sita.',
          thumbnailUrl: 'https://i.ytimg.com/vi/kHi1S_W4RQw/hqdefault.jpg',
          videoId: 'kHi1S_W4RQw',
        ),
        EntertainmentEpisode(
          episodeNumber: 4,
          title: 'Ep 4: Shri Ram Vanvas Gaman',
          hindiTitle: 'एपिसोड 4: श्री राम वनवास गमन व केवट प्रसंग',
          duration: '43m 50s',
          description: 'To uphold his father vow, Rama embarks on 14 years of exile with Sita and Lakshmana.',
          thumbnailUrl: 'https://i.ytimg.com/vi/sXgjMisiaiQ/hqdefault.jpg',
          videoId: 'sXgjMisiaiQ',
        ),
        EntertainmentEpisode(
          episodeNumber: 5,
          title: 'Ep 5: Bharat Milap va Paduka Sthapna',
          hindiTitle: 'एपिसोड 5: चित्रकूट में भरत मिलाप व चरण पादुका स्थापना',
          duration: '46m 20s',
          description: 'Bharat meets Rama in Chitrakoot and respectfully rules Ayodhya placing his sandals on the throne.',
          thumbnailUrl: 'https://i.ytimg.com/vi/oMA6zgnk13c/hqdefault.jpg',
          videoId: 'oMA6zgnk13c',
        ),
        EntertainmentEpisode(
          episodeNumber: 6,
          title: 'Ep 6: Sita Haran va Sugreev Mitrata',
          hindiTitle: 'एपिसोड 6: पंचवटी में सीता हरण व किष्किंधा मित्रता',
          duration: '48m 12s',
          description: 'Ravana deceitfully abducts Sita, leading Rama to forge an eternal friendship with Sugriva and Hanuman.',
          thumbnailUrl: 'https://i.ytimg.com/vi/fSCCYtaFu9c/hqdefault.jpg',
          videoId: 'fSCCYtaFu9c',
        ),
        EntertainmentEpisode(
          episodeNumber: 7,
          title: 'Ep 7: Lanka Dahan va Ravan Vadh',
          hindiTitle: 'एपिसोड 7: लंका दहन व रावण वध - धर्म की विजय',
          duration: '52m 30s',
          description: 'The monumental battle in Lanka concludes with the defeat of Ravana and triumph of righteous dharma.',
          thumbnailUrl: 'https://i.ytimg.com/vi/t1T8Wt6PjcI/hqdefault.jpg',
          videoId: 't1T8Wt6PjcI',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'devo_mahabharat',
      title: 'Mahabharat',
      hindiTitle: 'बी.आर. चोपड़ा - संपूर्ण महाभारत महागाथा',
      category: 'devotional',
      subCategory: 'mahabharat',
      categoryLabel: 'महाभारत महागाथा',
      language: 'Hindi',
      tagline: 'अथ श्री महाभारत कथा... धर्म और अधर्म का महासंग्राम',
      description: 'B.R. Chopra iconic masterpiece chronicling the dynastic struggle between the Pandavas and Kauravas, featuring the eternal Bhagavad Gita sermon.',
      cast: 'Nitish Bharadwaj, Mukesh Khanna, Gajendra Chauhan, Praveen Kumar, Pankaj Dheer',
      director: 'B.R. Chopra & Ravi Chopra',
      ageRating: 'U',
      releaseYear: '1988',
      durationOrSeasons: 'संपूर्ण 94 प्रसंग • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/TltC-AllzGY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/TltC-AllzGY/hqdefault.jpg',
      providerName: 'MSIXA Bhakti',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'TltC-AllzGY',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Shantanu va Ganga Katha',
          hindiTitle: 'एपिसोड 1: राजा शांतनु व देवी गंगा कथा - कुरुवंश',
          duration: '45m 12s',
          description: 'King Shantanu meets Goddess Ganga on the riverbanks, beginning the grand saga of Hastinapur.',
          thumbnailUrl: 'https://i.ytimg.com/vi/TltC-AllzGY/hqdefault.jpg',
          videoId: 'TltC-AllzGY',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Bheeshma Pratigya',
          hindiTitle: 'एपिसोड 2: देवव्रत की भीष्म प्रतिज्ञा व हस्तिनापुर',
          duration: '46m 30s',
          description: 'Devavrata takes an unbreakable vow of celibacy for his father happiness, earning the name Bheeshma.',
          thumbnailUrl: 'https://i.ytimg.com/vi/L85q761s0_4/hqdefault.jpg',
          videoId: 'L85q761s0_4',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Pandav va Kaurav Shiksha',
          hindiTitle: 'एपिसोड 3: पांडव-कौरव जन्म व गुरु द्रोणाचार्य शिक्षा',
          duration: '44m 20s',
          description: 'The young princes of Kuru dynasty train under Guru Dronacharya in warfare and archery.',
          thumbnailUrl: 'https://i.ytimg.com/vi/4JslGp9zCOQ/hqdefault.jpg',
          videoId: '4JslGp9zCOQ',
        ),
        EntertainmentEpisode(
          episodeNumber: 4,
          title: 'Ep 4: Lakshagriha Shadyantra',
          hindiTitle: 'एपिसोड 4: लाक्षागृह षड्यंत्र व हिडिंबा वध',
          duration: '45m 50s',
          description: 'Duryodhana plots to burn the Pandavas alive at Varnavata, but Vidura warns them in time.',
          thumbnailUrl: 'https://i.ytimg.com/vi/YECNmPegUZk/hqdefault.jpg',
          videoId: 'YECNmPegUZk',
        ),
        EntertainmentEpisode(
          episodeNumber: 5,
          title: 'Ep 5: Draupadi Swayamvar',
          hindiTitle: 'एपिसोड 5: पांचाल में द्रौपदी स्वयंवर व मत्स्य भेद',
          duration: '47m 15s',
          description: 'Arjuna pierces the eye of the rotating fish target, winning Princess Draupadi in marriage.',
          thumbnailUrl: 'https://i.ytimg.com/vi/r8uOSpEYAgc/hqdefault.jpg',
          videoId: 'r8uOSpEYAgc',
        ),
        EntertainmentEpisode(
          episodeNumber: 6,
          title: 'Ep 6: Dyut Sabha va Cheerharan',
          hindiTitle: 'एपिसोड 6: द्यूत सभा, शकुनी पासा व चीरहरण प्रसंग',
          duration: '50m 00s',
          description: 'The fateful game of dice in Hastinapur royal court where Krishna preserves Draupadi dignity.',
          thumbnailUrl: 'https://i.ytimg.com/vi/FUN0l6gcPW8/hqdefault.jpg',
          videoId: 'FUN0l6gcPW8',
        ),
        EntertainmentEpisode(
          episodeNumber: 7,
          title: 'Ep 7: Geeta Updesh va Kurukshetra Yuddh',
          hindiTitle: 'एपिसोड 7: कुरुक्षेत्र में श्री कृष्ण गीता उपदेश व महायुद्ध',
          duration: '55m 45s',
          description: 'Lord Krishna delivers the immortal Srimad Bhagavad Gita to despondent Arjuna on the battlefield.',
          thumbnailUrl: 'https://i.ytimg.com/vi/LDLYUMZwM8c/hqdefault.jpg',
          videoId: 'LDLYUMZwM8c',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'devo_krishna',
      title: 'Shri Krishna Leela',
      hindiTitle: 'रामानंद सागर - श्री कृष्णा बाल व युवा लीला',
      category: 'devotional',
      subCategory: 'krishna',
      categoryLabel: 'श्री कृष्ण लीला',
      language: 'Hindi',
      tagline: 'यदा यदा हि धर्मस्य... श्री कृष्ण लीला अमृत',
      description: 'The cherished devotional series by Ramanand Sagar tracing Lord Krishna divine birth, Vrindavan lilas, butter-stealing antics, and destruction of Kans.',
      cast: 'Swapnil Joshi, Sarvadaman D. Banerjee, Pinky Parikh',
      director: 'Ramanand Sagar',
      ageRating: 'U',
      releaseYear: '1993',
      durationOrSeasons: 'संपूर्ण बाल लीला • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/Gt907xk8Wus/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Gt907xk8Wus/hqdefault.jpg',
      providerName: 'MSIXA Bhakti',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Gt907xk8Wus',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Shri Krishna Janam va Gokul Aagman',
          hindiTitle: 'एपिसोड 1: मथुरा कारागार में जन्म व गोकुल आगमन',
          duration: '44m 10s',
          description: 'Devaki and Vasudeva witness divine manifestation in Mathura prison as Vasudeva carries infant Krishna across Yamuna.',
          thumbnailUrl: 'https://i.ytimg.com/vi/oOgw-okvBMA/hqdefault.jpg',
          videoId: 'oOgw-okvBMA',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Putna Vadh va Makhan Chori',
          hindiTitle: 'एपिसोड 2: पूतना मोक्ष व माखन चोरी लीला',
          duration: '43m 20s',
          description: 'Little Krishna liberates demoness Putana and enchants Yashoda and Gopis with his butter-stealing charms.',
          thumbnailUrl: 'https://i.ytimg.com/vi/PspXPHXMA6I/hqdefault.jpg',
          videoId: 'PspXPHXMA6I',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Kalia Naag Mardan Leela',
          hindiTitle: 'एपिसोड 3: यमुना में कालिया नाग मर्दन लीला',
          duration: '45m 05s',
          description: 'Krishna dances upon the many hoods of poisonous serpent Kaliya, purifying the waters of holy Yamuna.',
          thumbnailUrl: 'https://i.ytimg.com/vi/ufCDB2RSBsM/hqdefault.jpg',
          videoId: 'ufCDB2RSBsM',
        ),
        EntertainmentEpisode(
          episodeNumber: 4,
          title: 'Ep 4: Govardhan Dharan va Kans Vadh',
          hindiTitle: 'एपिसोड 4: गोवर्धन पर्वत धारण व कंस वध',
          duration: '48m 15s',
          description: 'Krishna lifts Mount Govardhan on his little finger to shield Brajwasis and slays tyrant King Kansa.',
          thumbnailUrl: 'https://i.ytimg.com/vi/qnSsCcRZVdE/hqdefault.jpg',
          videoId: 'qnSsCcRZVdE',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'devo_mahadev',
      title: 'Devon Ke Dev Mahadev',
      hindiTitle: 'देवों के देव महादेव - हर हर महादेव',
      category: 'devotional',
      subCategory: 'shiv',
      categoryLabel: 'महादेव दर्शन',
      language: 'Hindi',
      tagline: 'सत्यम शिवम सुंदरम... संपूर्ण शिव गाथा',
      description: 'The monumental saga of Lord Shiva, his deep meditation on Kailash, the divine love story with Sati and Parvati, and preservation of the cosmos.',
      cast: 'Mohit Raina, Sonarika Bhadoria, Mouni Roy, Saurabh Raj Jain',
      director: 'Nikhil Sinha',
      ageRating: 'U',
      releaseYear: '2011',
      durationOrSeasons: 'सुपरहिट प्रसंग • ऑल एपिसोड्स',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/VDkmy65fTWk/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/VDkmy65fTWk/hqdefault.jpg',
      providerName: 'MSIXA Bhakti',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'VDkmy65fTWk',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Shiv-Sati Vivah va Sati Aatmadaah',
          hindiTitle: 'एपिसोड 1: शिव-सती विवाह व यज्ञ में सती आत्मदाह',
          duration: '42m 10s',
          description: 'Sati marries Mahadev against King Daksha will and sacrifices herself in the sacrificial fire.',
          thumbnailUrl: 'https://i.ytimg.com/vi/-WBZxQsCaZs/hqdefault.jpg',
          videoId: '-WBZxQsCaZs',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Mata Parvati Tapasya va Shiv Vivah',
          hindiTitle: 'एपिसोड 2: माता पार्वती की घोर तपस्या व शिव विवाह',
          duration: '44m 30s',
          description: 'Parvati undergoes thousands of years of penance to awaken Mahadev from deep meditation.',
          thumbnailUrl: 'https://i.ytimg.com/vi/gETYWsTBhQE/hqdefault.jpg',
          videoId: 'gETYWsTBhQE',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Samudra Manthan va Neelkanth Avtar',
          hindiTitle: 'एपिसोड 3: समुद्र मंथन, हलाहल विष व नीलकंठ अवतार',
          duration: '46m 15s',
          description: 'Lord Shiva consumes the lethal Halahala poison churned from the ocean to save the universe.',
          thumbnailUrl: 'https://i.ytimg.com/vi/RW02XVL7zM0/hqdefault.jpg',
          videoId: 'RW02XVL7zM0',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'devo_hanuman_chalisa',
      title: 'Sampoorna Hanuman Chalisa & Aarti',
      hindiTitle: 'संपूर्ण श्री हनुमान चालीसा व दैनिक आरती संग्रह',
      category: 'devotional',
      subCategory: 'hanuman',
      categoryLabel: 'आरती व चालीसा',
      language: 'Hindi',
      tagline: 'संकट कटै मिटै सब पीरा... जो सुमिरै हनुमत बलबीरा',
      description: 'Sacred chanting of Shri Hanuman Chalisa, Sankatmochan Hanumanashtak, Bajrang Baan, and divine evening Aartis by Gulshan Kumar and Hariharan.',
      cast: 'Gulshan Kumar, Hariharan, Anuradha Paudwal',
      director: 'Bhakti Sagar',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: 'संपूर्ण चालीसा व 8 आरतियां',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/AETFvQonfV8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/AETFvQonfV8/hqdefault.jpg',
      providerName: 'MSIXA Bhakti',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'AETFvQonfV8',
      episodes: [
        EntertainmentEpisode(
          episodeNumber: 1,
          title: 'Shri Hanuman Chalisa (Hariharan)',
          hindiTitle: 'श्री हनुमान चालीसा - मूल पाठ व संकीर्तन',
          duration: '10m 00s',
          description: 'The world-famous divine chanting of Hanuman Chalisa sung by legendary Hariharan.',
          thumbnailUrl: 'https://i.ytimg.com/vi/AETFvQonfV8/hqdefault.jpg',
          videoId: 'AETFvQonfV8',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Jai Ambe Gauri & Aarti Kunjbihari Ki',
          hindiTitle: 'जय अम्बे गौरी व आरती कुंजबिहारी की',
          duration: '14m 20s',
          description: 'Sacred evening Aartis dedicated to Goddess Durga and Lord Krishna.',
          thumbnailUrl: 'https://i.ytimg.com/vi/-rKAOaS7Q3I/hqdefault.jpg',
          videoId: '-rKAOaS7Q3I',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Shiv Tandav Stotram',
          hindiTitle: 'शिव तांडव स्तोत्रम् - रावण रचित शक्तिशाली पाठ',
          duration: '09m 15s',
          description: 'The celestial rhythmic hymn in praise of Nataraja composed by Ravana.',
          thumbnailUrl: 'https://i.ytimg.com/vi/4qyXO5UhNDQ/hqdefault.jpg',
          videoId: '4qyXO5UhNDQ',
        ),
      ],
    ),

    // ----------------------------------------------------
    // 7. MORE BLOCKBUSTER MOVIES (All Categories)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'movie_jawan',
      title: 'Jawan',
      hindiTitle: 'जवान - शाहरुख खान ऑल-टाइम ब्लॉकबस्टर',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'रेडी... जब मैं विलन बनता हूं ना तो कोई हीरो नहीं टिकता!',
      description: 'An emotional action thriller of a man who is driven by a personal vendetta to rectify the wrongs in society, while keeping a promise made years ago.',
      cast: 'Shah Rukh Khan, Nayanthara, Vijay Sethupathi, Deepika Padukone',
      director: 'Atlee',
      ageRating: 'U/A 16+',
      releaseYear: '2023',
      durationOrSeasons: '2h 49m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/COv52Qyctws/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/COv52Qyctws/hqdefault.jpg',
      providerName: 'MSIXA Blockbusters',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'COv52Qyctws',
    ),
    EntertainmentTitle(
      id: 'movie_pathaan',
      title: 'Pathaan',
      hindiTitle: 'पठान - स्पाई यूनिवर्स फुल एक्शन',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन थ्रिलर',
      language: 'Hindi',
      tagline: 'अपनी कुर्सी की पेटी बांध लो... मौसम बिगड़ने वाला है!',
      description: 'An Indian RAW agent Pathaan embarks on a high-octane global mission to take down a private terror syndicate Outfit X led by rogue agent Jim.',
      cast: 'Shah Rukh Khan, Deepika Padukone, John Abraham, Salman Khan',
      director: 'Siddharth Anand',
      ageRating: 'U/A 13+',
      releaseYear: '2023',
      durationOrSeasons: '2h 26m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/vqu4z34wENw/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/vqu4z34wENw/hqdefault.jpg',
      providerName: 'MSIXA Blockbusters',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'vqu4z34wENw',
    ),
    EntertainmentTitle(
      id: 'movie_animal',
      title: 'Animal',
      hindiTitle: 'एनिमल - रणबीर कपूर व बॉबी देओल',
      category: 'movies',
      subCategory: 'action',
      categoryLabel: 'एक्शन ड्रामा',
      language: 'Hindi',
      tagline: 'बाप के लिए दुनिया जला दूंगा... रौंगटे खड़े करने वाला एक्शन',
      description: 'A son intense, obsessive love for his father spirals into a ruthless underworld rampage after an assassination attempt on his tycoon father life.',
      cast: 'Ranbir Kapoor, Anil Kapoor, Bobby Deol, Rashmika Mandanna, Triptii Dimri',
      director: 'Sandeep Reddy Vanga',
      ageRating: 'A 18+',
      releaseYear: '2023',
      durationOrSeasons: '3h 24m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/8FkLRUJj-o0/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/8FkLRUJj-o0/hqdefault.jpg',
      providerName: 'MSIXA Blockbusters',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '8FkLRUJj-o0',
    ),
    EntertainmentTitle(
      id: 'movie_stree_2',
      title: 'Stree 2',
      hindiTitle: 'स्त्री 2 - चंदेरी में सरकटे का आतंक',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'हॉरर कॉमेडी',
      language: 'Hindi',
      tagline: 'ओ स्त्री रक्षा करना! चंदेरी में फिर आया भूचाल',
      description: 'The town of Chanderi is terrorized once again by a headless demonic entity Sarkata, forcing Vicky, Bittu, Jana, and Rudra to summon Stree for salvation.',
      cast: 'Rajkummar Rao, Shraddha Kapoor, Pankaj Tripathi, Abhishek Banerjee, Aparshakti Khurana',
      director: 'Amar Kaushik',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '2h 27m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/KVnheXywIbY/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/KVnheXywIbY/hqdefault.jpg',
      providerName: 'MSIXA Blockbusters',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'KVnheXywIbY',
    ),
    EntertainmentTitle(
      id: 'movie_rrr_hindi',
      title: 'RRR (Hindi)',
      hindiTitle: 'आरआरआर - राम चरण व जूनियर एनटीआर',
      category: 'movies',
      subCategory: 'south_dubbed',
      categoryLabel: 'साउथ ब्लॉकबस्टर',
      language: 'Hindi',
      tagline: 'आग और पानी की ऐतिहासिक दोस्ती और जंग',
      description: 'A fearless revolutionary Alluri Sitarama Raju and an iron-willed tribal warrior Komaram Bheem join hands in 1920s Delhi against British tyrants.',
      cast: 'N. T. Rama Rao Jr., Ram Charan, Ajay Devgn, Alia Bhatt',
      director: 'S. S. Rajamouli',
      ageRating: 'U/A 16+',
      releaseYear: '2022',
      durationOrSeasons: '3h 02m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/Jt5sFRClaYo/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Jt5sFRClaYo/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'Jt5sFRClaYo',
    ),
    EntertainmentTitle(
      id: 'movie_3_idiots',
      title: '3 Idiots',
      hindiTitle: '3 इडियट्स - ऑल इज वैल!',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'ऑल-टाइम क्लासिक',
      language: 'Hindi',
      tagline: 'कामयाब होने के लिए नहीं, काबिल होने के लिए पढ़ो',
      description: 'Two friends search for their long-lost college buddy Rancho, reminiscing about their turbulent engineering college days under the eccentric Virus.',
      cast: 'Aamir Khan, R. Madhavan, Sharman Joshi, Kareena Kapoor, Boman Irani',
      director: 'Rajkumar Hirani',
      ageRating: 'U/A 13+',
      releaseYear: '2009',
      durationOrSeasons: '2h 50m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/VR57RxuGem8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/VR57RxuGem8/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'VR57RxuGem8',
    ),
    EntertainmentTitle(
      id: 'movie_drishyam_2',
      title: 'Drishyam 2',
      hindiTitle: 'दृश्यम 2 - 2 और 3 अक्टूबर का राज़',
      category: 'movies',
      subCategory: 'thriller',
      categoryLabel: 'क्राइम सस्पेंस',
      language: 'Hindi',
      tagline: 'केस री-ओपन हुआ है... क्या विजय अपने परिवार को बचा पाएगा?',
      description: 'Seven years after the case closed, a gripping series of unexpected events threatens to uncover the truth buried deep beneath the police station floor.',
      cast: 'Ajay Devgn, Akshaye Khanna, Tabu, Shriya Saran, Ishita Dutta',
      director: 'Abhishek Pathak',
      ageRating: 'U/A 13+',
      releaseYear: '2022',
      durationOrSeasons: '2h 20m',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/HqVdu_yM478/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/HqVdu_yM478/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: 'HqVdu_yM478',
    ),
    EntertainmentTitle(
      id: 'movie_bhool_bhulaiyaa_3',
      title: 'Bhool Bhulaiyaa 3',
      hindiTitle: 'भूल भुलैया 3 - रूह बाबा व मंजुलिका',
      category: 'movies',
      subCategory: 'comedy',
      categoryLabel: 'हॉरर कॉमेडी',
      language: 'Hindi',
      tagline: 'अमी जे तोमार... रूह बाबा का रक्तघाट महल में सामना',
      description: 'Rooh Baba travels to the royal palace of Raktaghat in Bengal only to encounter two vengeful spirits claiming to be the real Manjulika.',
      cast: 'Kartik Aaryan, Vidya Balan, Madhuri Dixit, Triptii Dimri',
      director: 'Anees Bazmee',
      ageRating: 'U/A 13+',
      releaseYear: '2024',
      durationOrSeasons: '2h 38m',
      quality: '4K Ultra HD',
      posterUrl: 'https://i.ytimg.com/vi/6YMY62tMLUA/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/6YMY62tMLUA/hqdefault.jpg',
      providerName: 'MSIXA Cinema',
      playbackType: PlaybackType.freeEmbed,
      availabilityLabel: 'Watch Free',
      videoId: '6YMY62tMLUA',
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
      isLive: title.isLive || title.category == 'live_tv',
    );
  }

  void _playLiveChannel(Map<String, String> channel) {
    _addToHistory(channel['id'] ?? 'live_channel');
    OttPlayerScreen.playMedia(
      context,
      title: channel['name'] ?? channel['hindiName'] ?? 'Live Channel',
      subtitle: channel['tagline'] ?? '24x7 Live Stream',
      streamUrl: channel['streamUrl'],
      category: channel['category'] ?? 'Live TV',
      quality: channel['quality'] ?? '1080p Full HD',
      isLive: true,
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
              (_selectedCategory == 'ott' && (t.category == 'movies' || t.category == 'tv_shows' || t.category == 'dramas' || t.category == 'devotional'));
          final matchesLang = _selectedLanguage == 'All' || t.language == _selectedLanguage;
          final matchesMovieSubCat = _selectedCategory != 'movies' ||
              _selectedMovieSubCategory == 'all' ||
              t.subCategory == _selectedMovieSubCategory;
          final matchesLiveSubCat = _selectedCategory != 'live_tv' ||
              _selectedLiveSubCategory == 'all' ||
              t.subCategory == _selectedLiveSubCategory;
          final matchesDevotionalSubCat = _selectedCategory != 'devotional' ||
              _selectedDevotionalSubCategory == 'all' ||
              t.subCategory == _selectedDevotionalSubCategory;
          final matchesSearch = q.isEmpty ||
              t.title.toLowerCase().contains(q) ||
              t.hindiTitle.toLowerCase().contains(q) ||
              t.tagline.toLowerCase().contains(q) ||
              t.categoryLabel.toLowerCase().contains(q) ||
              t.cast.toLowerCase().contains(q);
          return matchesCategory && matchesLang && matchesMovieSubCat && matchesLiveSubCat && matchesDevotionalSubCat && matchesSearch;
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
        final devotionalList = _catalog.where((t) => t.category == 'devotional').toList();
        final animeList = _catalog.where((t) => t.category == 'anime').toList();
        final kidsList = _catalog.where((t) => t.category == 'kids').toList();

        // Continue Watching items (curated + user history)
        final continueWatchingItems = [
          {
            'title': 'Kantara',
            'time': '1h 12m left',
            'progress': 0.45,
            'image': 'https://i.ytimg.com/vi/X9ulK9CRuJ0/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'movie_kantara')),
          },
          {
            'title': 'Mere Humsafar - Ep 05',
            'time': '12m left',
            'progress': 0.65,
            'image': 'https://i.ytimg.com/vi/7DEPWW5cnTg/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'drama_mere_humsafar')),
          },
          {
            'title': 'TVF Aspirants - Ep 01',
            'time': '28m left',
            'progress': 0.35,
            'image': 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
            'action': () => _playTitle(_catalog.firstWhere((t) => t.id == 'series_aspirants'), 0),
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
                              _buildPill('devotional', '🛕 Bhakti / Devotional'),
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
                          imageUrl: 'https://i.ytimg.com/vi/bAWfdP2lQ_M/hqdefault.jpg',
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
                                drama.title,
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
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 12. 24x7 LIVE BHAKTI & DARSHAN CHANNELS
              // ==========================================
              _buildSectionHeader('🔴 24x7 Live Bhakti & Darshan Channels', () => setState(() => _selectedCategory = 'devotional')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveDevotionalChannels),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 13. BHAKTI & DEVOTIONAL EPICS
              // ==========================================
              _buildSectionHeader('Bhakti & Devotional Epics (भक्ति दर्शन)', () => setState(() => _selectedCategory = 'devotional')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow(devotionalList),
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
      case 'devotional':
        return 'Bhakti & Devotional (भक्ति दर्शन)';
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

      // IF DEVOTIONAL TAB: Render Live Bhakti Channels + Devotional Sub-Filter Tabs
      if (_selectedCategory == 'devotional' && _searchQuery.isEmpty) ...[
        _buildSectionHeader('🔴 24x7 Live Bhakti & Darshan Channels', () {}),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        _buildVerifiedLiveChannelsCarousel(OpenOttResolverService.verifiedLiveDevotionalChannels),
        const SliverToBoxAdapter(child: SizedBox(height: 18)),

        // Devotional Sub-Category Pills
        SliverToBoxAdapter(
          child: SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSubCategoryPill(
                  label: '🛕 सभी भक्ति',
                  isSelected: _selectedDevotionalSubCategory == 'all',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'all'),
                ),
                _buildSubCategoryPill(
                  label: '🏹 संपूर्ण रामायण',
                  isSelected: _selectedDevotionalSubCategory == 'ramayan',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'ramayan'),
                ),
                _buildSubCategoryPill(
                  label: '⚔️ महाभारत',
                  isSelected: _selectedDevotionalSubCategory == 'mahabharat',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'mahabharat'),
                ),
                _buildSubCategoryPill(
                  label: '🦚 श्री कृष्ण लीला',
                  isSelected: _selectedDevotionalSubCategory == 'krishna',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'krishna'),
                ),
                _buildSubCategoryPill(
                  label: '🔱 महादेव व शिव',
                  isSelected: _selectedDevotionalSubCategory == 'shiv',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'shiv'),
                ),
                _buildSubCategoryPill(
                  label: '🚩 संकटमोचन हनुमान',
                  isSelected: _selectedDevotionalSubCategory == 'hanuman',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'hanuman'),
                ),
                _buildSubCategoryPill(
                  label: '🪔 दैनिक आरती व चालीसा',
                  isSelected: _selectedDevotionalSubCategory == 'aarti',
                  onTap: () => setState(() => _selectedDevotionalSubCategory = 'aarti'),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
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
                            Container(color: const Color(0xFF141C2E)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: CachedNetworkImage(
                                imageUrl: ch['logo'] ?? '',
                                fit: BoxFit.contain,
                                placeholder: (_, __) => const Center(
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white24),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => const Center(
                                  child: Icon(Icons.live_tv_rounded, color: Colors.white24, size: 28),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.35),
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.55),
                                  ],
                                ),
                              ),
                            ),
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
                      ch['name'] ?? ch['hindiName'] ?? '',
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
