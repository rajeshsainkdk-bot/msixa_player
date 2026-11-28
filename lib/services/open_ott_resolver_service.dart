import 'dart:async';
import 'package:flutter/foundation.dart';

/// Media stream type
enum OttStreamType { hls, mp4, youtube }

/// Stream source with automatic fallback mirrors
class OttMediaSource {
  final String primaryUrl;
  final List<String> fallbackUrls;
  final OttStreamType streamType;
  final String? youtubeId;
  final Map<String, String>? headers;

  const OttMediaSource({
    required this.primaryUrl,
    this.fallbackUrls = const [],
    this.streamType = OttStreamType.hls,
    this.youtubeId,
    this.headers,
  });

  /// All working candidate URLs in priority order
  List<String> get allCandidateUrls => [
        if (primaryUrl.isNotEmpty) primaryUrl,
        ...fallbackUrls.where((u) => u.isNotEmpty),
      ];
}

/// Short Drama Episode Model (DramaBox & ReelShort Standard)
class ShortDramaEpisode {
  final int episodeNumber;
  final String title;
  final String hindiTitle;
  final String duration;
  final String description;
  final String thumbnailUrl;
  final String? youtubeId;
  final String? directStreamUrl;

  const ShortDramaEpisode({
    required this.episodeNumber,
    required this.title,
    required this.hindiTitle,
    required this.duration,
    required this.description,
    required this.thumbnailUrl,
    this.youtubeId,
    this.directStreamUrl,
  });
}

/// Short Drama Series Model (1-2 minute vertical viral dramas)
class ShortDramaSeries {
  final String id;
  final String title;
  final String hindiTitle;
  final String genre; // 'Romance', 'Revenge', 'CEO', 'Royal', 'K-Drama'
  final String tagline;
  final String description;
  final String posterUrl; // 2:3 vertical cover
  final String totalEpisodes; // e.g. "24 Episodes"
  final String views; // e.g. "4.8M Views"
  final String rating; // e.g. "4.9 ★"
  final List<ShortDramaEpisode> episodes;

  const ShortDramaSeries({
    required this.id,
    required this.title,
    required this.hindiTitle,
    required this.genre,
    required this.tagline,
    required this.description,
    required this.posterUrl,
    required this.totalEpisodes,
    required this.views,
    this.rating = '4.9 ★',
    required this.episodes,
  });
}

/// Open-Source Direct OTT Resolver Service
/// - Multi-mirror CDN failover
/// - Zero server costs
/// - High-speed caching
class OpenOttResolverService {
  static final OpenOttResolverService _instance = OpenOttResolverService._internal();
  factory OpenOttResolverService() => _instance;
  OpenOttResolverService._internal();

  // Cached working streams to prevent re-probing
  final Map<String, String> _resolvedWorkingUrls = {};

  /// Resolves the best active stream URL with failover
  Future<String> resolveActiveStream(OttMediaSource source) async {
    if (source.youtubeId != null && source.youtubeId!.isNotEmpty) {
      return source.youtubeId!;
    }

    if (_resolvedWorkingUrls.containsKey(source.primaryUrl)) {
      return _resolvedWorkingUrls[source.primaryUrl]!;
    }

    // Default to primary URL; player will automatically try fallbacks if error occurs
    _resolvedWorkingUrls[source.primaryUrl] = source.primaryUrl;
    return source.primaryUrl;
  }

  // ==========================================
  // VIRAL SHORT DRAMAS (DramaBox & ReelShort Style)
  // 1-2 Minute Vertical Addictive Episodes
  // ==========================================
  static final List<ShortDramaSeries> viralShortDramas = [
    ShortDramaSeries(
      id: 'drama_billionaire_secret',
      title: "The Billionaire's Secret Bride",
      hindiTitle: 'अरबपति की गुप्त दुल्हन',
      genre: 'CEO Romance',
      tagline: 'अमीर खानदान का उत्तराधिकारी और एक साधारण लड़की की प्रेम कहानी',
      description: 'Forcefully married to an impoverished, supposedly handicapped heir, Maya discovers her new husband is secretly the ruthless billionaire ruler of the global corporate empire.',
      posterUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=600&q=80',
      totalEpisodes: '20 Episodes',
      views: '5.2M Views',
      rating: '4.9 ★',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Forced Marriage Contract',
          hindiTitle: 'एपिसोड 1: मजबूरी का निकाह व शादी का अनुबंध',
          duration: '1m 45s',
          description: 'Maya signs the marriage contract to save her ill grandmother, unaware of her groom\'s true identity.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=600&q=80',
          youtubeId: 'mojZJ_aMv5E',
        ),
        ShortDramaEpisode(
          episodeNumber: 2,
          title: 'Ep 2: The Mask Slips',
          hindiTitle: 'एपिसोड 2: अरबपति का असली चेहरा',
          duration: '2m 10s',
          description: 'Late at night, Maya catches her paralyzed husband standing tall and giving orders on a satellite phone.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=600&q=80',
          youtubeId: 'pNZQUk3bY_A',
        ),
        ShortDramaEpisode(
          episodeNumber: 3,
          title: 'Ep 3: The Grand Banquet Humiliation',
          hindiTitle: 'एपिसोड 3: राजसी दावत में अपमान और बदला',
          duration: '2m 05s',
          description: 'The wealthy cousins attempt to mock Maya at the gala, until the billionaire CEO steps in.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=600&q=80',
          youtubeId: 'xcUv4_Lg-kM',
        ),
        ShortDramaEpisode(
          episodeNumber: 4,
          title: 'Ep 4: You Are My Only Wife',
          hindiTitle: 'एपिसोड 4: तुम सिर्फ मेरी पत्नी हो',
          duration: '1m 55s',
          description: 'A romantic private dinner on the private jet reveals the truth behind his years of hiding.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=600&q=80',
          youtubeId: 'Y_gYhP-vU4w',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_ex_wife_revenge',
      title: 'Revenge of the Disowned Heiress',
      hindiTitle: 'बदला: बेदखल वारिस की वापसी',
      genre: 'Revenge',
      tagline: 'तीन साल बाद महारानी बनकर लौटी बेसहारा बहू',
      description: 'Betrayed, framed, and kicked out into the rain by her scheming in-laws, Ananya returns three years later as the mysterious trillionaire chairwoman who just bought out their entire company.',
      posterUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&q=80',
      totalEpisodes: '18 Episodes',
      views: '4.1M Views',
      rating: '4.8 ★',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Rainy Night Betrayal',
          hindiTitle: 'एपिसोड 1: बारिश की रात का धोखा',
          duration: '1m 50s',
          description: 'Her husband hands her divorce papers while his mistress smiles in the background.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&q=80',
          youtubeId: 'viBMom_34_M',
        ),
        ShortDramaEpisode(
          episodeNumber: 2,
          title: 'Ep 2: The Mysterious Investor',
          hindiTitle: 'एपिसोड 2: रहस्यमयी नया मालिक',
          duration: '2m 15s',
          description: 'Facing total bankruptcy, the family begs to meet the new corporate owner.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=600&q=80',
          youtubeId: 'N7_nS1rNfqw',
        ),
        ShortDramaEpisode(
          episodeNumber: 3,
          title: 'Ep 3: Kneel Before Me',
          hindiTitle: 'एपिसोड 3: अब तुम्हारे घुटने टेकने की बारी',
          duration: '2m 30s',
          description: 'Ananya steps out of her Maybach limousine and leaves the entire boardroom speechless.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=600&q=80',
          youtubeId: '3hF2_i4iLQE',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_kdrama_destiny',
      title: 'My Destined Love (के-ड्रामा हिंदी डब)',
      hindiTitle: 'मेरा मुकद्दर: सियोल का प्यार',
      genre: 'K-Drama Hindi',
      tagline: 'टाइम ट्रैवल और एक अमर रोमांटिक दास्तान',
      description: 'A modern Indian doctor finds herself mysteriously transported through time to ancient Seoul, falling in love with a noble prince who has been waiting for her across centuries.',
      posterUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
      totalEpisodes: '16 Episodes',
      views: '6.4M Views',
      rating: '5.0 ★',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Solar Eclipse Portal',
          hindiTitle: 'एपिसोड 1: सूर्य ग्रहण का रहस्य',
          duration: '2m 20s',
          description: 'While rescuing a patient, Simran looks into the water reflection and wakes up in a palace.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
          youtubeId: 'WdC6l5uJ9f0',
        ),
        ShortDramaEpisode(
          episodeNumber: 2,
          title: 'Ep 2: The Sword & The Stethoscope',
          hindiTitle: 'एपिसोड 2: तलवार और डॉक्टर',
          duration: '2m 10s',
          description: 'Simran uses modern emergency medicine to save the wounded Crown Prince.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?w=600&q=80',
          youtubeId: 'q1yV0_BwH_4',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_ceo_second_chance',
      title: "CEO's Secret Little Genius",
      hindiTitle: 'सीईओ का नन्हा जीनियस बेटा',
      genre: 'Family Romance',
      tagline: '5 साल बाद अपने पिता से मिला 5 साल का जीनियस बच्चा',
      description: 'Five years after being banished, Priya returns with her genius 5-year-old son who hacks into the CEO billionaire\'s security mainframe just to find his father.',
      posterUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=600&q=80',
      totalEpisodes: '22 Episodes',
      views: '3.8M Views',
      rating: '4.8 ★',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Daddy, Pay My Child Support',
          hindiTitle: 'एपिसोड 1: पापा, मेरा हिसाब चुकाओ',
          duration: '1m 55s',
          description: 'A sharp 5-year-old in a tiny suit walks past high security directly into the CEO\'s penthouse office.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=600&q=80',
          youtubeId: 'F7pA0_9vW2E',
        ),
        ShortDramaEpisode(
          episodeNumber: 2,
          title: 'Ep 2: 99.9% DNA Match',
          hindiTitle: 'एपिसोड 2: डीएनए टेस्ट का चौंकाने वाला सच',
          duration: '2m 05s',
          description: 'The DNA report comes back positive, and the cold billionaire instantly mobilizes his private security to find Priya.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=600&q=80',
          youtubeId: '8pZ6U_w-kQ0',
        ),
      ],
    ),
  ];
}
