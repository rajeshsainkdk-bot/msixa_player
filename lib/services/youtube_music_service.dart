import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models/song.dart';

/// Online Music Search & Instant MP3 Audio Stream Service for Msixa Player.
/// Searches online music directly in-app, resolves instant direct audio streams for
/// zero-wait playback, with zero third-party branding.
class YouTubeMusicService {
  static final YouTubeMusicService _instance = YouTubeMusicService._internal();
  factory YouTubeMusicService() => _instance;
  YouTubeMusicService._internal();

  static const MethodChannel _channel = MethodChannel('com.msixa.player/app_share');
  static final YoutubeExplode _ytClient = YoutubeExplode();
  final Map<String, String> _audioUrlCache = {};

  /// Cleans clutter and promotional tags from song titles for clean display
  static String cleanSongTitle(String raw) {
    var t = raw;
    t = t.replaceAll(RegExp(r'\((?:official\s*(?:video|audio|music\s*video|lyric\s*video)?|lyrics?|full\s*song|hd|4k|audio|visualizer)\)', caseSensitive: false), '');
    t = t.replaceAll(RegExp(r'\[(?:official\s*(?:video|audio|music\s*video|lyric\s*video)?|lyrics?|full\s*song|hd|4k|audio|visualizer)\]', caseSensitive: false), '');
    t = t.replaceAll(RegExp(r'\|.*$', caseSensitive: false), '');
    t = t.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    return t.isNotEmpty ? t : raw;
  }

  /// Searches for songs / audio tracks matching [query].
  Future<List<Song>> searchSongs(String query, {int limit = 15}) async {
    final clean = query.trim();
    if (clean.isEmpty) return [];

    try {
      final searchStr = clean.toLowerCase().contains('song') ||
              clean.toLowerCase().contains('audio') ||
              clean.toLowerCase().contains('album')
          ? clean
          : '$clean song';

      final results = await _ytClient.search
          .search(searchStr, filter: TypeFilters.video)
          .timeout(const Duration(seconds: 9));

      final List<Song> tracks = [];
      for (final v in results) {
        if (tracks.length >= limit) break;
        final durSec = v.duration?.inSeconds ?? 0;
        // Skip ultra-short reels/shorts under 45s unless explicitly short, and multi-hour livestreams
        if (durSec > 0 && (durSec < 45 || durSec > 1800)) continue;

        final vid = v.id.value;
        final cleanedTitle = cleanSongTitle(v.title);
        final cachedStream = _audioUrlCache[vid] ?? '';

        tracks.add(Song(
          id: 'yt_$vid',
          title: cleanedTitle,
          artist: v.author,
          album: 'Studio HD Audio',
          duration: durSec > 0 ? durSec : 210,
          streamUrl: cachedStream,
          coverUrl: v.thumbnails.highResUrl,
          genre: clean,
          subCategory: 'HD Audio',
          source: 'online',
          isFavorite: false,
          status: 'approved',
        ));
      }

      // Pre-warm audio streams for top 4 tracks in background for 0ms instant playback on tap
      for (int i = 0; i < tracks.length && i < 4; i++) {
        final rawVid = tracks[i].id.replaceFirst('yt_', '');
        if (!_audioUrlCache.containsKey(rawVid)) {
          resolveAudioStreamUrl(rawVid).catchError((_) => null);
        }
      }

      return tracks;
    } catch (e) {
      debugPrint('YouTubeMusicService searchSongs error: $e');
      return [];
    }
  }

  /// Returns cached audio stream URL if already pre-warmed
  String? resolveCachedUrl(String videoIdOrSongId) {
    final videoId = videoIdOrSongId.replaceFirst('yt_', '').trim();
    return _audioUrlCache[videoId];
  }

  /// Resolves the highest-bitrate direct audio-only stream URL for instant playback.
  Future<String?> resolveAudioStreamUrl(String videoIdOrSongId) async {
    final videoId = videoIdOrSongId.replaceFirst('yt_', '').trim();
    if (videoId.isEmpty) return null;

    if (_audioUrlCache.containsKey(videoId)) {
      return _audioUrlCache[videoId];
    }

    try {
      final manifest = await _ytClient.videos.streamsClient
          .getManifest(videoId)
          .timeout(const Duration(seconds: 10));

      final audioStreams = manifest.audioOnly.toList();
      if (audioStreams.isEmpty) {
        // Fallback to muxed audio+video if audioOnly is absent
        final muxed = manifest.muxed.toList()
          ..sort((a, b) => b.bitrate.bitsPerSecond.compareTo(a.bitrate.bitsPerSecond));
        if (muxed.isNotEmpty) {
          final url = muxed.first.url.toString();
          _audioUrlCache[videoId] = url;
          return url;
        }
        return null;
      }

      // Prefer MP4/M4A AAC audio (highest compatibility in Android ExoPlayer & MediaStore),
      // sorted by highest bitrate
      audioStreams.sort((a, b) {
        final aIsMp4 = a.container.name.toLowerCase().contains('mp4') ? 1 : 0;
        final bIsMp4 = b.container.name.toLowerCase().contains('mp4') ? 1 : 0;
        if (aIsMp4 != bIsMp4) return bIsMp4.compareTo(aIsMp4);
        return b.bitrate.bitsPerSecond.compareTo(a.bitrate.bitsPerSecond);
      });

      final url = audioStreams.first.url.toString();
      _audioUrlCache[videoId] = url;
      return url;
    } catch (e) {
      debugPrint('YouTubeMusicService resolveAudioStreamUrl error: $e');
      return null;
    }
  }

  /// Downloads & converts a YouTube song into an offline audio file in Download/Msixa/MP3.
  /// Returns the saved local [Song] ready for offline library playback, or null on failure.
  Future<Song?> convertAndSaveMp3(
    Song ytSong, {
    void Function(double progress)? onProgress,
  }) async {
    final videoId = ytSong.id.replaceFirst('yt_', '').trim();
    if (videoId.isEmpty) return null;

    try {
      final manifest = await _ytClient.videos.streamsClient
          .getManifest(videoId)
          .timeout(const Duration(seconds: 12));

      final audioStreams = manifest.audioOnly.toList()
        ..sort((a, b) {
          final aIsMp4 = a.container.name.toLowerCase().contains('mp4') ? 1 : 0;
          final bIsMp4 = b.container.name.toLowerCase().contains('mp4') ? 1 : 0;
          if (aIsMp4 != bIsMp4) return bIsMp4.compareTo(aIsMp4);
          return b.bitrate.bitsPerSecond.compareTo(a.bitrate.bitsPerSecond);
        });

      if (audioStreams.isEmpty) return null;
      final best = audioStreams.first;
      final isMp4 = best.container.name.toLowerCase().contains('mp4');
      final ext = isMp4 ? 'm4a' : best.container.name.toLowerCase();
      final mime = isMp4 ? 'audio/mp4' : 'audio/webm';

      final dir = Directory('/storage/emulated/0/Download/Msixa/MP3');
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }

      final safeTitle = ytSong.title
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final truncated = safeTitle.length > 60 ? safeTitle.substring(0, 60).trim() : safeTitle;
      final targetFile = File('${dir.path}/${truncated}_$videoId.$ext');

      final client = http.Client();
      try {
        final request = http.Request('GET', best.url);
        final response = await client.send(request);
        if (response.statusCode != 200) return null;

        final totalBytes = response.contentLength ?? best.size.totalBytes;
        int received = 0;
        final sink = targetFile.openWrite();

        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (totalBytes > 0 && onProgress != null) {
            onProgress((received / totalBytes).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
        await sink.close();
      } finally {
        client.close();
      }

      // Register in Android MediaStore so it appears immediately in Device Music
      try {
        await _channel.invokeMethod('scanMediaFile', {
          'path': targetFile.path,
          'mimeType': mime,
        });
      } catch (_) {}

      return ytSong.copyWith(
        id: 'device_yt_$videoId',
        streamUrl: targetFile.path,
        genre: 'Offline',
        subCategory: 'Msixa MP3 Downloads',
        source: 'Converted MP3 (HD Audio)',
      );
    } catch (e) {
      debugPrint('YouTubeMusicService convertAndSaveMp3 error: $e');
      return null;
    }
  }
}
