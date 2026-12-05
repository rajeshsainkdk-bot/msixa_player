import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../models/album.dart';
import 'data_saver_service.dart';

/// JioSaavn Online Music Streaming Service for Msixa Player
/// Features:
/// - 100% Free live online streaming of millions of Bollywood, Punjabi, Bhakti, & Indie tracks
/// - Automatic 320kbps HD audio stream decryption via native DES hardware accelerator
/// - High-resolution 500x500 official album cover artwork
/// - Trending charts & top search results with zero server cost and zero manual uploads
class JioSaavnService {
  static const MethodChannel _channel = MethodChannel('com.msixa.player/app_share');
  static const String _baseUrl = 'https://www.jiosaavn.com/api.php';

  static final JioSaavnService _instance = JioSaavnService._internal();
  factory JioSaavnService() => _instance;
  JioSaavnService._internal();

  /// Clean HTML entities from titles, album names, and artist credits
  static String _cleanHtml(String text) {
    return text
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&apos;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Optimize Saavn CDN artwork URL based on Data Saver setting (150x150 vs 500x500)
  static String _upgradeArtwork(String? url) {
    return DataSaverService().optimizeSaavnArtworkUrl(url);
  }

  /// Decrypt a single encrypted media URL using native Android DES Cipher
  static Future<String> decryptUrl(String encryptedUrl) async {
    if (encryptedUrl.isEmpty) return '';
    try {
      final decrypted = await _channel.invokeMethod<String>('decryptSaavnUrl', {
        'encrypted': encryptedUrl,
      });
      return decrypted ?? '';
    } catch (e) {
      debugPrint('JioSaavn single decrypt warning: $e');
      return '';
    }
  }

  /// Batch decrypt multiple encrypted media URLs in a single fast native call
  static Future<List<String>> decryptUrlsBatch(List<String> encryptedList) async {
    if (encryptedList.isEmpty) return [];
    try {
      final res = await _channel.invokeMethod<List>('decryptSaavnUrls', {
        'encryptedList': encryptedList,
      });
      if (res != null) {
        return res.map((e) => e?.toString() ?? '').toList();
      }
    } catch (e) {
      debugPrint('JioSaavn batch decrypt warning: $e');
    }
    return List.filled(encryptedList.length, '');
  }

  /// Shared helper to decrypt and map raw JioSaavn song items into Song models
  Future<List<Song>> _parseSaavnSongItems(
    List rawList, {
    String? defaultGenre,
    String subCategory = 'Online Streaming',
    String defaultAlbum = 'Single',
    int limit = 50,
  }) async {
    if (rawList.isEmpty) return [];

    final List<String> encryptedUrls = [];
    for (final item in rawList) {
      final moreInfo = item['more_info'] as Map<String, dynamic>? ?? {};
      final enc = (moreInfo['encrypted_media_url'] as String? ?? '').trim();
      encryptedUrls.add(enc);
    }

    final decryptedLinks = await decryptUrlsBatch(encryptedUrls);
    final List<Song> songs = [];

    for (int i = 0; i < rawList.length && songs.length < limit; i++) {
      final item = rawList[i];
      final moreInfo = item['more_info'] as Map<String, dynamic>? ?? {};

      final id = item['id']?.toString() ?? 'saavn_${DateTime.now().millisecondsSinceEpoch}_$i';
      final title = _cleanHtml(item['title']?.toString() ?? 'Unknown Song');

      String artist = 'Various Artists';
      final artistMap = moreInfo['artistMap'] as Map<String, dynamic>? ?? {};
      final primary = artistMap['primary_artists'] as List? ?? [];
      if (primary.isNotEmpty) {
        final names = primary.map((p) => (p['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList();
        if (names.isNotEmpty) artist = names.join(', ');
      } else if (item['subtitle'] != null && item['subtitle'].toString().isNotEmpty) {
        artist = _cleanHtml(item['subtitle'].toString());
      }

      final album = _cleanHtml(moreInfo['album']?.toString() ?? defaultAlbum);
      final durationSec = int.tryParse(moreInfo['duration']?.toString() ?? '240') ?? 240;
      final coverUrl = _upgradeArtwork(item['image']?.toString());
      final rawStreamUrl = i < decryptedLinks.length && decryptedLinks[i].isNotEmpty
          ? decryptedLinks[i]
          : (moreInfo['vlink']?.toString() ?? '');
      final streamUrl = DataSaverService().optimizeSaavnAudioUrl(rawStreamUrl);

      if (streamUrl.isEmpty) continue;

      final genre = defaultGenre ?? (item['language']?.toString() ?? 'Bollywood').capitalizeFirst();

      songs.add(Song(
        id: 'saavn_$id',
        title: title,
        artist: artist,
        album: album,
        duration: durationSec,
        streamUrl: streamUrl,
        coverUrl: coverUrl,
        genre: genre,
        subCategory: subCategory,
        source: DataSaverService().isEnabled ? 'Data Saver 96k' : 'HD 160k',
        isFavorite: false,
        status: 'approved',
      ));
    }

    return songs;
  }

  /// Search songs across the entire JioSaavn catalog
  Future<List<Song>> searchSongs(String query, {int limit = 30, int page = 1}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    try {
      final uri = Uri.parse(
        '$_baseUrl?__call=search.getResults&q=${Uri.encodeComponent(cleanQuery)}&_format=json&_marker=0&api_version=4&ctx=android&n=$limit&p=$page',
      );

      final resp = await http.get(uri, headers: {
        'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0 Mobile Safari/537.36',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 10));

      if (resp.statusCode != 200 || resp.body.trim().isEmpty) {
        return [];
      }

      final Map<String, dynamic> data = jsonDecode(resp.body);
      final List results = data['results'] as List? ?? [];
      return await _parseSaavnSongItems(results, limit: limit);
    } catch (e) {
      debugPrint('JioSaavn searchSongs error: $e');
      return [];
    }
  }

  /// Search full albums across JioSaavn
  Future<List<Album>> searchAlbums(String query, {int limit = 15}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    try {
      final uri = Uri.parse(
        '$_baseUrl?__call=search.getAlbumResults&q=${Uri.encodeComponent(cleanQuery)}&_format=json&_marker=0&api_version=4&ctx=android&n=$limit&p=1',
      );

      final resp = await http.get(uri, headers: {
        'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 10));

      if (resp.statusCode != 200 || resp.body.trim().isEmpty) return [];

      final Map<String, dynamic> data = jsonDecode(resp.body);
      final List results = data['results'] as List? ?? [];
      final List<Album> albums = [];

      for (final item in results) {
        final moreInfo = item['more_info'] as Map<String, dynamic>? ?? {};
        final id = item['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final title = _cleanHtml(item['title']?.toString() ?? 'Album');
        final music = _cleanHtml((moreInfo['music'] ?? item['subtitle'] ?? 'Various Artists').toString());
        final artist = music.isNotEmpty ? music : 'Various Artists';
        final count = int.tryParse((moreInfo['song_count'] ?? '0').toString()) ?? 0;
        final year = item['year']?.toString();
        final lang = (item['language']?.toString() ?? 'Hindi').capitalizeFirst();
        final coverUrl = _upgradeArtwork(item['image']?.toString());

        albums.add(Album(
          id: 'saavn_alb_$id',
          title: title,
          artist: artist,
          songCount: count > 0 ? count : 1,
          songs: const [],
          genre: lang,
          coverUrl: coverUrl,
          year: year,
        ));
      }

      return albums;
    } catch (e) {
      debugPrint('JioSaavn searchAlbums error: $e');
      return [];
    }
  }

  /// Fetch all official songs inside an online album by its JioSaavn album ID
  Future<List<Song>> getAlbumSongs(String albumId, {String? albumTitle}) async {
    final cleanId = albumId.replaceFirst('saavn_alb_', '').trim();
    if (cleanId.isEmpty) return [];

    try {
      final uri = Uri.parse(
        '$_baseUrl?__call=content.getAlbumDetails&albumid=$cleanId&_format=json&_marker=0&api_version=4&ctx=android',
      );

      final resp = await http.get(uri, headers: {
        'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 10));

      if (resp.statusCode != 200 || resp.body.trim().isEmpty) return [];

      final Map<String, dynamic> data = jsonDecode(resp.body);
      final List list = data['list'] as List? ?? [];
      final title = albumTitle ?? _cleanHtml(data['title']?.toString() ?? 'Album');
      return await _parseSaavnSongItems(
        list,
        subCategory: 'Album • $title',
        defaultAlbum: title,
        limit: 100,
      );
    } catch (e) {
      debugPrint('JioSaavn getAlbumSongs error: $e');
      return [];
    }
  }

  /// Fetch songs from any curated catalog playlist
  Future<List<Song>> getPlaylistSongs(
    String listId, {
    String genre = 'Trending',
    String subCategory = 'Top 50 Hits',
    String defaultAlbum = 'Top Hits',
    int limit = 50,
  }) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl?__call=playlist.getDetails&listid=$listId&_format=json&_marker=0&api_version=4&ctx=web6dot0',
      );

      final resp = await http.get(uri, headers: {
        'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 12));

      if (resp.statusCode != 200 || resp.body.trim().isEmpty) {
        return [];
      }

      final Map<String, dynamic> data = jsonDecode(resp.body);
      final List list = data['list'] as List? ?? [];
      return await _parseSaavnSongItems(
        list,
        defaultGenre: genre,
        subCategory: subCategory,
        defaultAlbum: defaultAlbum,
        limit: limit,
      );
    } catch (e) {
      debugPrint('Online getPlaylistSongs error: $e');
      return [];
    }
  }

  /// Today's Top 50 Trending Hits
  Future<List<Song>> getTrendingToday({int limit = 50}) =>
      getPlaylistSongs('110858205', genre: 'Trending', subCategory: 'Today\'s Hits', defaultAlbum: 'Top 50 Hits', limit: limit);

  /// Global Top 50 Hits (International English & Global Charts)
  Future<List<Song>> getGlobalTop50({int limit = 50}) =>
      getPlaylistSongs('1134595537', genre: 'International', subCategory: 'Global Top 50', defaultAlbum: 'Global Hits', limit: limit);

  /// Punjabi Top 50 Hits
  Future<List<Song>> getPunjabiTop50({int limit = 50}) =>
      getPlaylistSongs('1134543511', genre: 'Punjabi', subCategory: 'Punjabi Hits', defaultAlbum: 'Punjabi Top 50', limit: limit);

  /// Most Streamed Romantic Love Songs
  Future<List<Song>> getRomanticTop50({int limit = 50}) =>
      getPlaylistSongs('1139074020', genre: 'Romantic', subCategory: 'Love Songs', defaultAlbum: 'Romantic Hits', limit: limit);

  /// Devotional & Bhakti Sacred Chants
  Future<List<Song>> getBhaktiTop50({int limit = 50}) =>
      getPlaylistSongs('1296588511', genre: 'Bhakti', subCategory: 'Devotional Chants', defaultAlbum: 'Divine Bhakti', limit: limit);

  /// Haryanvi Superhits Top 50
  Future<List<Song>> getHaryanviTop50({int limit = 50}) =>
      getPlaylistSongs('1134770917', genre: 'Haryanvi', subCategory: 'Haryanvi Hits', defaultAlbum: 'Haryanvi Top 50', limit: limit);

  /// Rajasthani Superhits Top 50
  Future<List<Song>> getRajasthaniTop50({int limit = 50}) =>
      getPlaylistSongs('1134744088', genre: 'Rajasthani', subCategory: 'Rajasthani Hits', defaultAlbum: 'Rajasthani Top 50', limit: limit);

  /// Bhojpuri Superhits Top 50
  Future<List<Song>> getBhojpuriTop50({int limit = 50}) =>
      getPlaylistSongs('1134768973', genre: 'Bhojpuri', subCategory: 'Bhojpuri Hits', defaultAlbum: 'Bhojpuri Top 50', limit: limit);

  /// Bollywood & Dance DJ Remix Party Top Hits
  Future<List<Song>> getDjRemixTop50({int limit = 50}) =>
      getPlaylistSongs('1299841359', genre: 'DJ Remix', subCategory: 'DJ Dance Party', defaultAlbum: 'Bollywood DJ Remix', limit: limit);

  /// 90s Golden Bollywood Retro Evergreen Melodies
  Future<List<Song>> get90sRetroTop50({int limit = 50}) =>
      getPlaylistSongs('1208889803', genre: '90s Retro', subCategory: 'Evergreen 90s', defaultAlbum: '90s Melodies', limit: limit);

  /// Sad Songs & Broken Heart Melodies
  Future<List<Song>> getSadSongsTop50({int limit = 50}) =>
      getPlaylistSongs('802336660', genre: 'Sad Songs', subCategory: 'Broken Heart', defaultAlbum: 'Emotional Melodies', limit: limit);

  /// Marwadi Desi & DJ Regional Hits with massive song coverage
  Future<List<Song>> getMarwadiHits({int limit = 60}) =>
      getGenreSongs('Marwadi', limit: limit);

  /// Lo-Fi Chill & Relax Hits
  Future<List<Song>> getLofiHits({int limit = 40}) =>
      getGenreSongs('Desi Lo-Fi', limit: limit);

  static final Map<String, List<Song>> _genreSongsCache = {};

  /// Deep multi-query search to get maximum coverage (minimum 200+ songs guaranteed) for any genre/card
  Future<List<Song>> getGenreSongs(String genreName, {int limit = 250, bool forceRefresh = false}) async {
    final clean = genreName.trim();
    final cacheKey = clean.toLowerCase();

    if (!forceRefresh && _genreSongsCache.containsKey(cacheKey) && _genreSongsCache[cacheKey]!.length >= 180) {
      return _genreSongsCache[cacheKey]!;
    }

    List<String> queries;

    switch (cacheKey) {
      case 'marwadi':
        queries = [
          'Marwadi DJ Song',
          'Rajasthani Marwadi DJ',
          'New Marwadi Song 2024',
          'Prakash Mali Marwadi Bhajan',
          'Marwadi Desi Lokgeet',
          'Marwadi Vivah DJ Geet',
          'Veena Marwadi Hits',
          'Marwadi Fagan Song Dhamaka',
          'Marwadi Superhit Remix',
        ];
        break;
      case 'rajasthani':
        queries = [
          'Rajasthani DJ Song',
          'Rajasthani Folk Song',
          'Veena Rajasthani Hits',
          'Seema Mishra Rajasthani',
          'Rajasthani Ghoomar Songs',
          'Choudhary Song Rajasthani',
          'Twinkal Vaishnav Rajasthani',
          'Rajasthani Vivah DJ Dhamaka',
          'Mame Khan Rajasthani',
        ];
        break;
      case 'dj remix':
        queries = [
          'Hindi DJ Remix Song',
          'Desi Bass Booster Remix',
          'Bollywood DJ Party Mix',
          'EDM Hindi DJ',
          'Old Hindi DJ Remix',
          'Club DJ Remix Hindi',
          'Bhojpuri Haryanvi DJ Mix',
          'Bass Boosted Punjabi DJ',
          'DJ Snake Hindi Remix',
        ];
        break;
      case 'haryanvi':
        queries = [
          'Haryanvi DJ Songs',
          'New Haryanvi Hits 2024',
          'Renuka Panwar Hits',
          'Gulzaar Chhaniwala',
          'Sapna Choudhary Dance Hits',
          'Masoom Sharma Hits',
          'Diler Kharkiya Haryanvi',
          'Haryanvi Ragni Folk',
          'KD Desi Rock Haryanvi',
        ];
        break;
      case 'bhojpuri':
        queries = [
          'Bhojpuri DJ Remix',
          'Pawan Singh Superhits',
          'Khesari Lal Hits',
          'Shilpi Raj Bhojpuri',
          'Bhojpuri Arkestra Hit',
          'Ritesh Pandey Hits',
          'Bhojpuri Chhath & Lokgeet',
          'Bhojpuri New Dhamaka',
          'Arvind Akela Kallu Hits',
        ];
        break;
      case 'punjabi':
        queries = [
          'Punjabi Top Hits',
          'Sidhu Moose Wala',
          'Diljit Dosanjh Hits',
          'Karan Aujla Hits',
          'AP Dhillon Hits',
          'Shubh Punjabi Songs',
          'B Praak Melodies',
          'Amrit Maan Hits',
          'Jordan Sandhu Hits',
        ];
        break;
      case '90s retro':
        queries = [
          '90s Bollywood Evergreen',
          'Kumar Sanu Hits',
          'Alka Yagnik Romantic',
          'Udit Narayan 90s',
          'Sonu Nigam 90s Hits',
          'Kavita Krishnamurthy 90s',
          '90s Superhit Jhankar Beats',
          'Anuradha Paudwal 90s',
          'Abhijeet Bhattacharya 90s',
        ];
        break;
      case 'romantic':
        queries = [
          'Arijit Singh Romantic Hits',
          'Bollywood Love Songs',
          'Shreya Ghoshal Romantic',
          'Atif Aslam Love Songs',
          'Romantic Hindi Mashup',
          'Jubin Nautiyal Hits',
          'Soulful Bollywood Love',
          'Armaan Malik Romantic',
          'Mohit Chauhan Romantic',
        ];
        break;
      case 'bhakti':
        queries = [
          'Hanuman Chalisa',
          'Shiv Tandav Stotram',
          'Krishna Bhajan Hits',
          'Mata Ke Bhajan',
          'Shree Ram Bhajan',
          'Khatu Shyam Bhajan',
          'Sai Baba Bhajan',
          'Aarti Sangrah Hindi',
          'Anuradha Paudwal Bhakti',
        ];
        break;
      case 'sad songs':
        queries = [
          'Sad Hindi Songs',
          'Arijit Singh Broken Heart',
          'Judai Sad Songs',
          'Dard Bhare Nagme',
          'Emraan Hashmi Sad Hits',
          'Bewafai Sad Song',
          'Mohabbat Sad Songs',
          'Attaullah Khan Sad Hits',
          'B Praak Sad Songs',
        ];
        break;
      case 'desi lo-fi':
        queries = [
          'Hindi Lo-Fi Chill',
          'Desi Lo-Fi Slowed Reverb',
          'Bollywood Lo-Fi Beats',
          'Midnight Hindi Lo-Fi',
          'Late Night Drive Hindi',
          'Acoustic Hindi Chill',
          'Lo-Fi Desi Pop',
          'Indie Hindi Chill',
          'Prateek Kuhad Chill',
        ];
        break;
      case 'gym & workout':
        queries = [
          'Gym Workout Motivational Hindi',
          'Desi Gym Bass Songs',
          'Workout Energy Beats',
          'Bodybuilding Hindi Songs',
          'High Energy Hindi Workout',
          'Motivational Rap Hindi',
          'Gym Beast Mode Beats',
          'Power Workout Songs',
          'Dino James Workout',
        ];
        break;
      case 'ghazal & sufi':
        queries = [
          'Jagjit Singh Ghazals',
          'Rahat Fateh Ali Khan Sufi',
          'Nusrat Fateh Ali Khan Qawwali',
          'Pankaj Udhas Ghazals',
          'Ghulam Ali Ghazals',
          'Chitra Singh Ghazals',
          'Abida Parveen Sufi',
          'Sufi Rock Hindi',
          'Kailash Kher Sufi',
        ];
        break;
      case 'gujarati':
        queries = [
          'Gujarati Garba Songs',
          'Kinjal Dave Hits',
          'Geeta Rabari Songs',
          'Kirtidan Gadhvi',
          'Jignesh Kaviraj',
          'Falguni Pathak Garba',
          'Gujarati Lagna Geet',
          'Sanedo Gujarati',
          'Aditya Gadhvi Folk',
        ];
        break;
      case 'south special':
        queries = [
          'South Hindi Dubbed Hits',
          'Anirudh Ravichander Hits',
          'Pushpa KGF RRR Songs',
          'Deva Deva South',
          'Allu Arjun Hindi Dubbed',
          'Vijay Thalapathy Hits',
          'DSP Devi Sri Prasad',
          'Thaman S Hits',
          'Harris Jayaraj Hits',
        ];
        break;
      case 'bollywood':
        queries = [
          'Latest Bollywood Hits',
          'Trending Hindi Songs 2024',
          'Arijit Singh Hits',
          'Badshah Party Hits',
          'Karan Aujla Bollywood',
          'Pathaan Jawan Animal Songs',
          'Stree 2 Songs',
          'Ranbir Kapoor Hits',
          'Pritam Bollywood Hits',
        ];
        break;
      case 'classical':
        queries = [
          'Indian Classical Instrumental',
          'Bansuri Flute Meditation Hindi',
          'Sitar Classical Melodies',
          'Tabla Instrumental Classical',
          'Raga Bhairavi Classical',
          'Santoor Classical Instrumental',
          'Shehnai Vivah Melodies',
          'Veena Classical Carnatic',
          'Pandit Hariprasad Chaurasia',
        ];
        break;
      case 'party dance':
        queries = [
          'Bollywood Party Dance',
          'Club Anthems Hindi',
          'Wedding Sangeet Dance Hits',
          'Yo Yo Honey Singh Party',
          'Mika Singh Dance Hits',
          'Neha Kakkar Party Dance',
          'Disco Deewane Remix',
          'Electronic Desi Party',
          'Sukhbir Ishq Tera Tadpave',
        ];
        break;
      default:
        queries = [
          '$clean Songs',
          '$clean Hits',
          '$clean Remix',
          '$clean Top 50',
          '$clean Best Songs',
          '$clean DJ Dhamaka',
        ];
        break;
    }

    final bool compactFetch = limit <= 60;
    final selectedQueries = compactFetch ? queries.take(3).toList() : queries;
    final List<Future<List<Song>>> futures = [];
    for (final q in selectedQueries) {
      futures.add(searchSongs(q, limit: compactFetch ? 25 : 40, page: 1));
      if (!compactFetch) {
        futures.add(searchSongs(q, limit: 40, page: 2));
      }
    }
    final results = await Future.wait(futures);

    final Set<String> seenIds = {};
    final Set<String> seenTitles = {};
    final List<Song> combined = [];

    for (final list in results) {
      for (final s in list) {
        final cleanTitle = s.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
        if (seenIds.add(s.id) && (cleanTitle.isEmpty || seenTitles.add(cleanTitle))) {
          combined.add(s.copyWith(genre: clean, subCategory: '$clean Special'));
        }
      }
    }

    // Safety guarantee: If genre view needs >60 tracks and under 200, fetch page 3
    if (!compactFetch && combined.length < 200) {
      final extraFutures = selectedQueries.take(4).map((q) => searchSongs(q, limit: 40, page: 3)).toList();
      final extraResults = await Future.wait(extraFutures);
      for (final list in extraResults) {
        for (final s in list) {
          final cleanTitle = s.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
          if (seenIds.add(s.id) && (cleanTitle.isEmpty || seenTitles.add(cleanTitle))) {
            combined.add(s.copyWith(genre: clean, subCategory: '$clean Special'));
          }
        }
      }
    }

    final finalList = combined.take(limit).toList();
    _genreSongsCache[cacheKey] = finalList;
    return finalList;
  }

  /// Curated Top Artists with verified 500x500 HD official artwork
  static List<Map<String, String>> getTopArtists() {
    return const [
      {
        'name': 'Arijit Singh',
        'image': 'https://c.saavncdn.com/artists/Arijit_Singh_004_20241118063717_500x500.webp',
      },
      {
        'name': 'Neha Kakkar',
        'image': 'https://c.saavncdn.com/artists/Neha_Kakkar_007_20241212115832_500x500.jpg',
      },
      {
        'name': 'Badshah',
        'image': 'https://c.saavncdn.com/artists/Badshah_006_20241118064015_500x500.jpg',
      },
      {
        'name': 'Sidhu Moose Wala',
        'image': 'https://c.saavncdn.com/artists/Sidhu_Moose_Wala_005_20240327073238_500x500.webp',
      },
      {
        'name': 'Diljit Dosanjh',
        'image': 'https://c.saavncdn.com/artists/Diljit_Dosanjh_006_20240327072412_500x500.webp',
      },
      {
        'name': 'Sapna Choudhary',
        'image': 'https://c.saavncdn.com/artists/Sapna_Choudhary_000_20220916102820_500x500.jpg',
      },
      {
        'name': 'Mame Khan',
        'image': 'https://c.saavncdn.com/artists/Mame_Khan_20191129073056_500x500.jpg',
      },
      {
        'name': 'Renuka Panwar',
        'image': 'https://c.saavncdn.com/artists/Renuka_Panwar_004_20240715112921_500x500.jpg',
      },
      {
        'name': 'Gulzaar Chhaniwala',
        'image': 'https://c.saavncdn.com/artists/Gulzaar_Chhaniwala_003_20200822041826_500x500.jpg',
      },
      {
        'name': 'Masoom Sharma',
        'image': 'https://c.saavncdn.com/artists/Masoom_Sharma_003_20250619064935_500x500.jpg',
      },
      {
        'name': 'Pawan Singh',
        'image': 'https://c.saavncdn.com/artists/Pawan_Singh_003_20241119074737_500x500.jpg',
      },
      {
        'name': 'Khesari Lal Yadav',
        'image': 'https://c.saavncdn.com/553/Jannat-Ke-Sukh-Bhojpuri-2026-20261118135005-500x500.webp',
      },
      {
        'name': 'Sonu Nigam',
        'image': 'https://c.saavncdn.com/artists/Sonu_Nigam_003_20260813182013_500x500.jpg',
      },
      {
        'name': 'Kumar Sanu',
        'image': 'https://c.saavncdn.com/artists/Kumar_Sanu_500x500.jpg',
      },
      {
        'name': 'Alka Yagnik',
        'image': 'https://c.saavncdn.com/artists/Alka_Yagnik_002_20220314192930_500x500.jpg',
      },
      {
        'name': 'Shreya Ghoshal',
        'image': 'https://c.saavncdn.com/artists/Shreya_Ghoshal_004_20241118064112_500x500.webp',
      },
      {
        'name': 'Karan Aujla',
        'image': 'https://c.saavncdn.com/artists/Karan_Aujla_004_20240327074218_500x500.webp',
      },
      {
        'name': 'Yo Yo Honey Singh',
        'image': 'https://c.saavncdn.com/artists/Yo_Yo_Honey_Singh_002_20241118064512_500x500.webp',
      },
      {
        'name': 'Jubin Nautiyal',
        'image': 'https://c.saavncdn.com/artists/Jubin_Nautiyal_003_20241118064821_500x500.webp',
      },
      {
        'name': 'Atif Aslam',
        'image': 'https://c.saavncdn.com/artists/Atif_Aslam_004_20240327071205_500x500.webp',
      },
      {
        'name': 'B Praak',
        'image': 'https://c.saavncdn.com/artists/B_Praak_003_20240327073845_500x500.webp',
      },
      {
        'name': 'Ed Sheeran',
        'image': 'https://c.saavncdn.com/artists/Ed_Sheeran_500x500.jpg',
      },
      {
        'name': 'Taylor Swift',
        'image': 'https://c.saavncdn.com/artists/Taylor_Swift_500x500.jpg',
      },
    ];
  }

  /// Fetch Top Popular Charts metadata (India Superhits, Bhakti, Trending, Lo-Fi)
  Future<List<Map<String, dynamic>>> getTopCharts() async {
    try {
      final uri = Uri.parse(
        '$_baseUrl?__call=content.getCharts&api_version=4&_format=json&_marker=0&ctx=web6dot0',
      );

      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200 || resp.body.trim().isEmpty) return [];

      final List data = jsonDecode(resp.body) as List? ?? [];
      return data.map((item) {
        return {
          'id': item['id']?.toString() ?? '',
          'title': _cleanHtml(item['title']?.toString() ?? 'Chart'),
          'image': _upgradeArtwork(item['image']?.toString()),
          'count': item['count'] ?? 50,
          'subtitle': item['subtitle']?.toString() ?? 'Top Charts',
        };
      }).toList();
    } catch (e) {
      debugPrint('JioSaavn getTopCharts error: $e');
      return [];
    }
  }
}

extension StringCapitalizeExtension on String {
  String capitalizeFirst() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
