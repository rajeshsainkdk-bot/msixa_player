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
    // 1. FEATURED DRAMAS & SHOWS (100% Real Full In-App Playback)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'drama_tere_bin',
      title: 'Tere Bin (Trending Drama)',
      hindiTitle: 'तेरे बिन - भावुक प्रेम कहानी',
      category: 'dramas',
      categoryLabel: 'Romantic Drama',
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
      categoryLabel: 'Family Drama',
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
    EntertainmentTitle(
      id: 'series_aspirants',
      title: 'TVF Aspirants (Complete Season)',
      hindiTitle: 'एस्पिरेंट्स - यूपीएससी की तैयारी',
      category: 'tv_shows',
      categoryLabel: 'Web Series',
      language: 'Hindi',
      tagline: 'तीन दोस्तों की यूपीएससी यात्रा, संघर्ष और जीत',
      description: 'The journey of three UPSC aspirants - Abhilash, Guri, and SK - through the lanes of Old Rajinder Nagar, Delhi, portraying the harsh realities, love, and friendships made during the toughest civil services examination in India.',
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
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Positive Raho Yaar',
          hindiTitle: 'एपिसोड 3: पॉजिटिव रहो यार',
          duration: '48m 15s',
          description: 'Friendship undergoes severe strain as prelims results are announced.',
          thumbnailUrl: 'https://i.ytimg.com/vi/WeWXC_ivl5s/hqdefault.jpg',
          videoId: 'WeWXC_ivl5s',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_kota_factory',
      title: 'Kota Factory (All Episodes)',
      hindiTitle: 'कोटा फैक्ट्री - आईआईटी की तैयारी',
      category: 'tv_shows',
      categoryLabel: 'Web Series',
      language: 'Hindi',
      tagline: 'भारत की पहली ब्लैक एंड व्हाइट शिक्षा सीरीज़',
      description: 'Dedicated to Shrimati SL Loney ji, Shri Irodov ji, and Maan-neey HC Verma ji, Kota Factory portrays the life of Vaibhav, an IIT-JEE aspirant navigating the hyper-competitive coaching hub of Kota alongside Jeetu Bhaiya.',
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
          description: 'Vaibhav arrives in Kota, gets assigned to the lowest batch A10, and meets Jeetu Bhaiya.',
          thumbnailUrl: 'https://i.ytimg.com/vi/JWbnEt3xuos/hqdefault.jpg',
          videoId: 'JWbnEt3xuos',
        ),
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Assembly Line',
          hindiTitle: 'एपिसोड 2: असेंबली लाइन',
          duration: '38m 40s',
          description: 'Struggling with insomnia and Inorganic Chemistry, Vaibhav seeks Jeetu Bhaiya’s 21-day rule.',
          thumbnailUrl: 'https://i.ytimg.com/vi/zW-fcAGzEew/hqdefault.jpg',
          videoId: 'zW-fcAGzEew',
        ),
        EntertainmentEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Optimization',
          hindiTitle: 'एपिसोड 3: ऑप्टिमाइजेशन',
          duration: '42m 18s',
          description: 'Preparation for the batch shuffling test puts friendships and study plans to test.',
          thumbnailUrl: 'https://i.ytimg.com/vi/gIwgSpEg6ZY/hqdefault.jpg',
          videoId: 'gIwgSpEg6ZY',
        ),
      ],
    ),
    EntertainmentTitle(
      id: 'series_dhindora',
      title: 'Dhindora (Full Comedy Series)',
      hindiTitle: 'ढिंढोरा - भुवन बाम की कॉमेडी सीरीज़',
      category: 'tv_shows',
      categoryLabel: 'Comedy Drama',
      language: 'Hindi',
      tagline: 'एक मिडिल-क्लास परिवार और 11 करोड़ की लॉटरी',
      description: 'A middle-class family’s everyday mundane life takes a wild, uproarious turn when the father wins an 11 Crore jackpot lottery, sparking hilarious chaos, greedy relatives, and endless misadventures.',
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
        EntertainmentEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Bass Kar Babloo',
          hindiTitle: 'एपिसोड 2: बस कर बब्लू',
          duration: '20m 45s',
          description: 'News spreads through the colony and long-lost relatives make sudden visits.',
          thumbnailUrl: 'https://i.ytimg.com/vi/7oKiAPIJ7nU/hqdefault.jpg',
          videoId: '7oKiAPIJ7nU',
        ),
      ],
    ),

    // ----------------------------------------------------
    // 2. MOVIES (100% Free Verified Full Movies & Cinema)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'movie_andaz_apna_apna',
      title: 'Andaz Apna Apna (4K Ultra HD)',
      hindiTitle: 'अंदाज़ अपना अपना (4K रीमास्टर्ड)',
      category: 'movies',
      categoryLabel: 'Classic Comedy',
      language: 'Hindi',
      tagline: 'अमर और प्रेम की अमर कॉमेडी क्लासिक',
      description: 'Two irresponsible slackers, Amar and Prem, compete to woo a multimillionaire heiress named Raveena, unknowingly dodging the bumbling criminal mastermind Crime Master Gogo and Teja.',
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
      id: 'movie_phir_hera_pheri',
      title: 'Phir Hera Pheri (Full Movie HD)',
      hindiTitle: 'फिर हेरा फेरी - फुल मूवी',
      category: 'movies',
      categoryLabel: 'Cult Comedy',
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
      id: 'movie_dhamaal',
      title: 'Dhamaal (Full Movie HD)',
      hindiTitle: 'धमाल - फुल कॉमेडी मूवी',
      category: 'movies',
      categoryLabel: 'Adventure Comedy',
      language: 'Hindi',
      tagline: 'गोवा के बड़े डब्ल्यू के नीचे छुपा खजाना!',
      description: 'Four good-for-nothing slacker buddies race against an obsessive police inspector to find 10 crore rupees buried under a mysterious big W in St. Sebastian Garden, Goa.',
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
      id: 'movie_welcome',
      title: 'Welcome (Full Movie HD)',
      hindiTitle: 'वेलकम - फुल मूवी',
      category: 'movies',
      categoryLabel: 'Blockbuster Comedy',
      language: 'Hindi',
      tagline: 'डॉन की शरीफ बहन से शादी की मजेदार दास्तान',
      description: 'Two underworld kingpins, Uday Shetty and Majnu Bhai, desperately look for a respectable groom for their sweet sister Sanjana, leading to uproarious comedic confusion with Rajiv and Dr. Ghunghroo.',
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
      id: 'movie_chup_chup_ke',
      title: 'Chup Chup Ke (Full Movie HD)',
      hindiTitle: 'चुप चुप के - फुल मूवी',
      category: 'movies',
      categoryLabel: 'Romantic Comedy',
      language: 'Hindi',
      tagline: 'कर्ज से बचने का सबसे अनोखा नाटक',
      description: 'To escape insurmountable village debt, Jeetu attempts suicide but ends up caught in a Gujarati mansion pretending to be deaf and mute, falling for the daughter Shruti.',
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
    EntertainmentTitle(
      id: 'movie_kantara',
      title: 'Kantara (Cinema Special)',
      hindiTitle: 'कांतारा - दैवीय लोक कथा',
      category: 'movies',
      categoryLabel: 'Action Folklore',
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
      availabilityLabel: 'Watch Now',
      videoId: 'A2SrzL0p70w',
    ),

    // ----------------------------------------------------
    // 3. 24x7 LIVE TV CHANNELS (Verified In-App Live Streams)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'live_aaj_tak_hd',
      title: 'Aaj Tak HD (आज तक एचडी)',
      hindiTitle: 'आज तक एचडी 24x7 लाइव',
      category: 'live_tv',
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
      posterUrl: 'https://i.ytimg.com/vi/Nq2wYlWFucg/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Nq2wYlWFucg/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://feeds.intoday.in/aajtak/api/aajtakhd/master.m3u8',
      videoId: 'Nq2wYlWFucg',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '142.8K Watching',
    ),
    EntertainmentTitle(
      id: 'live_india_tv',
      title: 'India TV HD (इंडिया टीवी लाइव)',
      hindiTitle: 'इंडिया टीवी एचडी 24x7 लाइव',
      category: 'live_tv',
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
      posterUrl: 'https://i.ytimg.com/vi/Xmm3Kr5P1Uw/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/Xmm3Kr5P1Uw/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://vg-indiatv-waves.vgcdn.net/vglive-sk-394591/playlist.m3u8',
      videoId: 'Xmm3Kr5P1Uw',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '98.5K Watching',
    ),
    EntertainmentTitle(
      id: 'live_abp_news',
      title: 'ABP News HD (एबीपी न्यूज़)',
      hindiTitle: 'एबीपी न्यूज़ 24x7 लाइव',
      category: 'live_tv',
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
      posterUrl: 'https://i.ytimg.com/vi/nyd-xznCpJc/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/nyd-xznCpJc/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://abpmitv.akamaized.net/hls/live/2042842/abpnews/master.m3u8',
      videoId: 'nyd-xznCpJc',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '76.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_ndtv_india',
      title: 'NDTV India HD (एनडीटीवी इंडिया)',
      hindiTitle: 'एनडीटीवी इंडिया 24x7 लाइव',
      category: 'live_tv',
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
      posterUrl: 'https://i.ytimg.com/vi/FkwtmaSJh3k/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/FkwtmaSJh3k/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://ndtvindiaelemarchana.akamaized.net/hls/live/2003679/ndtvindia/master.m3u8',
      videoId: 'FkwtmaSJh3k',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '84.2K Watching',
    ),
    EntertainmentTitle(
      id: 'live_dangal_tv',
      title: 'Dangal TV (दंगल टीवी)',
      hindiTitle: 'दंगल टीवी - पारिवारिक धारावाहिक',
      category: 'live_tv',
      categoryLabel: 'Entertainment',
      language: 'Hindi',
      tagline: 'भारत का सबसे लोकप्रिय पारिवारिक मनोरंजन चैनल',
      description: '24x7 continuous stream of popular Hindi family dramas, mythological sagas, and entertainment shows from Dangal TV network.',
      cast: 'Dangal Stars and Ensemble',
      director: 'Enterr10 Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '720p HD',
      posterUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/0Kl1ucZuSZ8/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://live-dangal.akamaized.net/liveabr/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '115.6K Watching',
    ),
    EntertainmentTitle(
      id: 'live_b4u_movies',
      title: 'B4U Movies (बी4यू मूवीज)',
      hindiTitle: 'बी4यू मूवीज - नॉन-स्टॉप बॉलीवुड',
      category: 'live_tv',
      categoryLabel: 'Movies',
      language: 'Hindi',
      tagline: '24 घंटे नॉन-स्टॉप सुपरहिट हिंदी फ़िल्में',
      description: '24x7 non-stop Hindi blockbuster cinema featuring classic Bollywood hits, romance, action, and comedy films.',
      cast: 'Bollywood Stars',
      director: 'B4U Television Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/A2SrzL0p70w/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://amg01408-amg01408c7-amgplt0747.playout.now3.amagi.tv/b4umo001/playlist.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '138.4K Watching',
    ),
    EntertainmentTitle(
      id: 'live_9xm_music',
      title: '9XM (नाइन एक्स एम म्यूजिक)',
      hindiTitle: '9XM - नॉन-स्टॉप बॉलीवुड म्यूज़िक',
      category: 'live_tv',
      categoryLabel: 'Music',
      language: 'Hindi',
      tagline: 'लेटेस्ट बॉलीवुड हिट्स, पार्टी ट्रैक्स और मज़ा',
      description: 'India’s favorite Bollywood music channel streaming 24x7 chartbuster songs, animated humor with Bade-Chote, and latest music videos.',
      cast: 'Bade-Chote, Top Singers',
      director: '9X Media Network',
      ageRating: 'U',
      releaseYear: '2024',
      durationOrSeasons: '24x7 LIVE',
      quality: '1080p HD',
      posterUrl: 'https://i.ytimg.com/vi/nyd-xznCpJc/hqdefault.jpg',
      bannerUrl: 'https://i.ytimg.com/vi/nyd-xznCpJc/hqdefault.jpg',
      providerName: 'MSIXA Stream',
      playbackType: PlaybackType.freeEmbed,
      streamUrl: 'https://wiselp.wiseplayout.com/9XM/master.m3u8',
      availabilityLabel: 'Watch Live',
      isLive: true,
      viewerCount: '92.1K Watching',
    ),

    // ----------------------------------------------------
    // 4. ANIME & KIDS (Verified In-App Streams)
    // ----------------------------------------------------
    EntertainmentTitle(
      id: 'anime_motu_patlu',
      title: 'Motu Patlu & Mystery of Nagmani (Hindi Animation)',
      hindiTitle: 'मोटू पतलू और नागमणि का रहस्य (फुल मूवी)',
      category: 'anime',
      categoryLabel: 'Hindi Animation',
      language: 'Hindi',
      tagline: 'फुरफुरी नगर की सबसे बड़ी जादुई यात्रा',
      description: 'Motu and Patlu embark on a high-stakes adventure across mysterious lands to protect the legendary Nagmani from greedy bandits with the help of Dr. Jhatka and Chingam.',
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
      categoryLabel: 'Kids Animation',
      language: 'Hindi',
      tagline: 'लड्डू की शक्ति और ढोलकपुर की रक्षा',
      description: 'Bheem and his group of friends defend the prosperous kingdom of Dholakpur from evil warlords, giant sorcerers, and forest beasts with courage and wit.',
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
          final matchesSearch = q.isEmpty ||
              t.title.toLowerCase().contains(q) ||
              t.hindiTitle.toLowerCase().contains(q) ||
              t.tagline.toLowerCase().contains(q) ||
              t.categoryLabel.toLowerCase().contains(q) ||
              t.cast.toLowerCase().contains(q);
          return matchesCategory && matchesLang && matchesSearch;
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
              // 7. BLOCKBUSTER MOVIES (Full Movies HD & 4K)
              // ==========================================
              _buildSectionHeader('Blockbuster Movies', () => setState(() => _selectedCategory = 'movies')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow(moviesList),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 8. 24x7 LIVE TV CHANNELS (Instant ExoPlayer)
              // ==========================================
              _buildSectionHeader('24x7 Live TV Channels', () => setState(() => _selectedCategory = 'live_tv')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildLiveTvRow(liveList),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 9. TOP WEB SERIES (All Episodes)
              // ==========================================
              _buildSectionHeader('Top Web Series', () => setState(() => _selectedCategory = 'tv_shows')),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              _buildHorizontalTitlesRow(seriesList),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ==========================================
              // 10. ANIME & KIDS SPECIALS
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
        return 'Movies';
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
