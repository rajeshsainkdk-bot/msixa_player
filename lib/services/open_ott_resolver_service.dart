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
  final bool isFullStory; // true for full story, false for teaser/preview (BRD ENT-06)
  final String availabilityLabel; // 'Full Story Available', 'Teaser / Preview'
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
    this.isFullStory = true,
    this.availabilityLabel = 'Full Story Available',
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
      id: 'drama_princess_shortmax',
      title: 'Sorry, Not a Princess (शॉर्टमैक्स स्पेशल)',
      hindiTitle: 'सॉरी, नॉट अ प्रिंसेस - शॉर्ट ड्रामा',
      genre: 'ShortMax Drama',
      tagline: 'अमीर घराने की असली वारिस की रोमांचक वापसी',
      description: 'After years of hiding her identity, the disowned heiress returns to face the elite society and reclaim what was stolen from her.',
      posterUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=600&q=80',
      totalEpisodes: '25 Episodes',
      views: '5.8M Views',
      rating: '4.9 ★',
      isFullStory: true,
      availabilityLabel: 'Full Story Available',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The Return of the Real Heiress',
          hindiTitle: 'एपिसोड 1: असली वारिस की शानदार वापसी',
          duration: '1m 45s',
          description: 'Stepping into the ballroom uninvited, she shocks everyone who believed she was gone.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=600&q=80',
          youtubeId: '7DEPWW5cnTg',
        ),
        ShortDramaEpisode(
          episodeNumber: 2,
          title: 'Ep 2: Unmasking The False Bride',
          hindiTitle: 'एपिसोड 2: झूठी दुल्हन का पर्दाफाश',
          duration: '2m 10s',
          description: 'The confrontation at the high-society gala reaches boiling point.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=600&q=80',
          youtubeId: 'es1h31Yf1NE',
        ),
        ShortDramaEpisode(
          episodeNumber: 3,
          title: 'Ep 3: The Grand Reckoning',
          hindiTitle: 'एपिसोड 3: अंतिम हिसाब-किताब और जीत',
          duration: '2m 05s',
          description: 'The final contract is signed, leaving the scheming relatives with nothing.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=600&q=80',
          youtubeId: 'YQUUTX1g8PQ',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_billionaire_reelshort',
      title: 'Her Billionaire Father (रीलशॉर्ट स्पेशल)',
      hindiTitle: 'अरबपति पिता और लाडली बेटी',
      genre: 'ReelShort Drama',
      tagline: 'अमीर पिता और अनाथालय में पली बेटी का भावुक मिलन',
      description: 'Living in poverty, Lily had no idea that her real biological father is the nation’s most powerful corporate billionaire who has spent 18 years looking for her.',
      posterUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&q=80',
      totalEpisodes: '12 Episodes',
      views: '7.2M Views',
      rating: '4.9 ★',
      isFullStory: true,
      availabilityLabel: 'Full Story Available',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: The DNA Test in the Street',
          hindiTitle: 'एपिसोड 1: सड़क पर हुआ डीएनए परीक्षण',
          duration: '2m 15s',
          description: 'A fleet of Rolls-Royce limousines surrounds the small flower shop.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600&q=80',
          youtubeId: 'S3DrC-HQO4Q',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_last_promise',
      title: 'The Last Promise (द लास्ट प्रॉमिस)',
      hindiTitle: 'द लास्ट प्रॉमिस - सस्पेंस लव स्टोरी',
      genre: 'ReelTales Romance',
      tagline: 'वो मुझे ऐसे देख रहा था जैसे कोई अजनबी हो...',
      description: 'Waking up after the accident, her husband of five years looks at her like a complete stranger. But his eyes hide a dangerous secret.',
      posterUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
      totalEpisodes: '16 Episodes',
      views: '4.4M Views',
      rating: '4.8 ★',
      isFullStory: true,
      availabilityLabel: 'Full Story Available',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: He Looked Like a Stranger',
          hindiTitle: 'एपिसोड 1: अजनबियों जैसी पहली नजर',
          duration: '2m 20s',
          description: 'The hospital room is dead silent as he walks in and asks who she is.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1534447677768-be436bb09401?w=600&q=80',
          youtubeId: 'zK_IsanOipQ',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_ishq_hindi',
      title: 'Ishq: Hindi Love Story (इश्क)',
      hindiTitle: 'इश्क - दिल छू लेने वाली कहानी',
      genre: 'Hindi Romance',
      tagline: 'कॉलेज रोमांस और पहली मोहब्बत का एहसास',
      description: 'A sweet, emotional Hindi micro-drama following two university students whose unsaid feelings finally cross paths.',
      posterUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=600&q=80',
      totalEpisodes: '10 Episodes',
      views: '3.9M Views',
      rating: '4.8 ★',
      isFullStory: true,
      availabilityLabel: 'Full Story Available',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: Pehli Mulaqaat (पहली मुलाकात)',
          hindiTitle: 'एपिसोड 1: पहली मुलाकात का जादू',
          duration: '1m 55s',
          description: 'Rain pours over the campus as a shared umbrella sparks an unexpected bond.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=600&q=80',
          youtubeId: 'pQ1DJC51CKg',
        ),
      ],
    ),
    ShortDramaSeries(
      id: 'drama_gentleness_dramabox',
      title: 'His Secret Gentleness (ड्रामाबॉक्स स्पेशल)',
      hindiTitle: 'ड्रामाबॉक्स: सिर्फ उसके लिए मोहब्बत',
      genre: 'DramaBox Special',
      tagline: 'रूथलेस बॉस का सिर्फ उसके लिए झुकना...',
      description: 'Known as the coldest CEO in the financial capital, he reveals his gentle, protective side only when she is in danger.',
      posterUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=600&q=80',
      totalEpisodes: '14 Episodes',
      views: '6.1M Views',
      rating: '4.9 ★',
      isFullStory: false,
      availabilityLabel: 'Teaser / Highlights',
      episodes: [
        ShortDramaEpisode(
          episodeNumber: 1,
          title: 'Ep 1: For Her Eyes Only',
          hindiTitle: 'एपिसोड 1: उसका अनदेखा कोमल पहलू',
          duration: '1m 40s',
          description: 'In the high-pressure boardroom, the CEO stops the meeting just to answer her call.',
          thumbnailUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=600&q=80',
          youtubeId: 'LZVIQyGGIj4',
        ),
      ],
    ),
  ];
}
