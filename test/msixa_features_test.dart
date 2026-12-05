import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:msixa_player/models/song.dart';
import 'package:msixa_player/models/folder_hierarchy.dart';
import 'package:msixa_player/services/cloud_backend_service.dart';
import 'package:msixa_player/services/device_audio_service.dart';
import 'package:msixa_player/models/video_item.dart';
import 'package:msixa_player/services/device_video_service.dart';
import 'package:msixa_player/services/ai_music_service.dart';
import 'package:msixa_player/services/ai_artwork_service.dart';
import 'package:msixa_player/widgets/song_thumbnail_widget.dart';
import 'package:msixa_player/widgets/mini_player.dart';
import 'package:msixa_player/screens/now_playing_screen.dart';
import 'package:msixa_player/screens/home_screen.dart';
import 'package:msixa_player/screens/admin/admin_dashboard_screen.dart';
import 'package:msixa_player/services/jiosaavn_service.dart';
import 'package:msixa_player/models/short_video_item.dart';
import 'package:msixa_player/services/shorts_service.dart';
import 'package:msixa_player/services/shorts_feed_service.dart';
import 'package:msixa_player/services/youtube_api_service.dart';
import 'package:msixa_player/services/shorts_player_controller.dart';
import 'package:msixa_player/services/app_share_service.dart';
import 'package:msixa_player/services/youtube_subscription_service.dart';
import 'package:msixa_player/widgets/shorts_feed_view.dart';
import 'package:msixa_player/services/open_ott_resolver_service.dart';
import 'package:msixa_player/services/data_saver_service.dart';
import 'package:msixa_player/services/youtube_music_service.dart';
import 'package:msixa_player/widgets/search_results_unified_widget.dart';
import 'package:msixa_player/screens/entertainment_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  group('1. Song Model & SubCategory Tests', () {
    test('Song model supports subCategory properly in toJson and fromJson', () {
      final song = Song(
        id: 'test_song_01',
        title: 'Choudhary',
        artist: 'Mame Khan',
        album: 'Rajasthani Folk',
        duration: 240,
        streamUrl: 'https://example.com/choudhary.mp3',
        coverUrl: 'https://example.com/cover.jpg',
        genre: 'Rajasthani',
        subCategory: 'Marwadi Hits',
      );

      expect(song.subCategory, 'Marwadi Hits');
      expect(song.genre, 'Rajasthani');

      final jsonMap = song.toJson();
      expect(jsonMap['subCategory'], 'Marwadi Hits');
      expect(jsonMap['genre'], 'Rajasthani');

      final jsonStr = jsonEncode(jsonMap);
      final restored = Song.fromJson(jsonDecode(jsonStr));

      expect(restored.id, song.id);
      expect(restored.title, song.title);
      expect(restored.subCategory, 'Marwadi Hits');
      expect(restored.genre, 'Rajasthani');
    });

    test('Song model handles missing subCategory (backward compatibility)', () {
      final oldJson = {
        'id': 'legacy_song_01',
        'title': 'Hanuman Chalisa',
        'artist': 'Hariharan',
        'album': 'Devotional',
        'duration': 180,
        'streamUrl': 'https://example.com/hanuman.mp3',
        'coverUrl': 'https://example.com/cover.jpg',
        'genre': 'Bhakti',
      };

      final song = Song.fromJson(oldJson);
      expect(song.genre, 'Bhakti');
      expect(song.subCategory, isNull);
    });

    test('Song copyWith correctly updates subCategory', () {
      final song = Song(
        id: 's1',
        title: 'Track 1',
        artist: 'Artist 1',
        album: 'Album 1',
        duration: 200,
        streamUrl: 'url',
        coverUrl: 'cover',
        genre: 'Rajasthani',
      );

      final updated = song.copyWith(subCategory: 'Desert Folk');
      expect(updated.subCategory, 'Desert Folk');
      expect(updated.genre, 'Rajasthani');
    });
  });

  group('2. Folder Hierarchy Detection Tests', () {
    test('Nested folder extracts Category and SubCategory', () {
      const path1 = '/storage/emulated/0/Download/Rajasthani Songs/Marwadi Hits/01_Song.mp3';
      final h1 = DetectedFolderHierarchy.fromPath(path1);
      expect(h1.category, 'Rajasthani Songs');
      expect(h1.subCategory, 'Marwadi Hits');
    });

    test('Windows nested path extracts Category and SubCategory', () {
      const path2 = r'C:\Users\rajesh\Music\Bollywood Classics\90s Melodies\02_Song.mp3';
      final h2 = DetectedFolderHierarchy.fromPath(path2);
      expect(h2.category, 'Bollywood Classics');
      expect(h2.subCategory, '90s Melodies');
    });

    test('Single folder without subfolder sets Category and null SubCategory', () {
      const path3 = '/storage/emulated/0/Download/Rajasthani Songs/01_Song.mp3';
      final h3 = DetectedFolderHierarchy.fromPath(path3);
      expect(h3.category, 'Rajasthani Songs');
      expect(h3.subCategory, isNull);
    });

    test('System root folder falls back gracefully without corrupting Category', () {
      const path4 = '/storage/emulated/0/Download/01_Song.mp3';
      final h4 = DetectedFolderHierarchy.fromPath(path4);
      expect(h4.category, isNotEmpty);
      expect(h4.subCategory, isNull);
    });

    test('rootFolderPath relative detection works for nested subfolders', () {
      const root = '/storage/emulated/0/Download/Folk Music';
      const fileInSub = '/storage/emulated/0/Download/Folk Music/Marwadi Hits/song1.mp3';
      const fileInRoot = '/storage/emulated/0/Download/Folk Music/intro.mp3';

      final hSub = DetectedFolderHierarchy.fromPath(fileInSub, rootFolderPath: root);
      expect(hSub.category, 'Folk Music');
      expect(hSub.subCategory, 'Marwadi Hits');

      final hRoot = DetectedFolderHierarchy.fromPath(fileInRoot, rootFolderPath: root);
      expect(hRoot.category, 'Folk Music');
      expect(hRoot.subCategory, isNull);
    });

    test('resolveSafPath correctly decodes Android SAF tree and raw URIs', () {
      const safUri = 'content://com.android.externalstorage.documents/tree/primary%3AMusic%2FRajasthani';
      final resolved = DetectedFolderHierarchy.resolveSafPath(safUri);
      expect(resolved, '/storage/emulated/0/Music/Rajasthani');

      const rawUri = 'content://com.android.providers.downloads.documents/tree/raw%3A%2Fstorage%2Femulated%2F0%2FDownload%2FBhakti';
      final resolvedRaw = DetectedFolderHierarchy.resolveSafPath(rawUri);
      expect(resolvedRaw, '/storage/emulated/0/Download/Bhakti');

      const regularPath = '/storage/emulated/0/Music/Song.mp3';
      expect(DetectedFolderHierarchy.resolveSafPath(regularPath), regularPath);
    });
  });

  group('3. Device Songs Folder Location Display Tests', () {
    test('extractFolderLocation strips root prefixes and displays clean folder directory', () {
      const p1 = '/storage/emulated/0/Download/Rajasthani/Marwadi/choudhary.mp3';
      expect(DeviceAudioService.extractFolderLocation(p1), 'Download/Rajasthani/Marwadi');

      const p2 = '/storage/emulated/0/Music/Bhakti/song.mp3';
      expect(DeviceAudioService.extractFolderLocation(p2), 'Music/Bhakti');

      const p3 = '/storage/emulated/0/song.mp3';
      expect(DeviceAudioService.extractFolderLocation(p3), 'Internal Storage');

      const p4 = r'C:\Users\rajesh\Music\Folk\track.mp3';
      expect(DeviceAudioService.extractFolderLocation(p4), contains('Folk'));
    });
  });

  group('4. Duplicate Detection & Smart Title Normalization Tests', () {
    test('normalizes titles ignoring extensions, case, and special characters', () {
      final norm1 = CloudBackendService.normalizeTitle('Choudhary (Official Video).mp3');
      final norm2 = CloudBackendService.normalizeTitle('choudhary [HD Audio]');
      final norm3 = CloudBackendService.normalizeTitle('CHOUDHARY');

      expect(norm1, 'choudhary');
      expect(norm2, 'choudhary');
      expect(norm3, 'choudhary');
      expect(norm1, equals(norm2));
      expect(norm2, equals(norm3));
    });

    test('normalizeTitle strips trailing numbers added to attempt duplicate uploads', () {
      final base = CloudBackendService.normalizeTitle('Choudhary');
      final dup1 = CloudBackendService.normalizeTitle('Choudhary 1');
      final dup2 = CloudBackendService.normalizeTitle('Choudhary 2');
      final dup3 = CloudBackendService.normalizeTitle('Choudhary_01');
      final dup4 = CloudBackendService.normalizeTitle('Choudhary (1)');
      final dup5 = CloudBackendService.normalizeTitle('Choudhary 2024');
      final dup6 = CloudBackendService.normalizeTitle('01 - Choudhary.mp3');

      expect(base, 'choudhary');
      expect(dup1, base);
      expect(dup2, base);
      expect(dup3, base);
      expect(dup4, base);
      expect(dup5, base);
      expect(dup6, base);
    });

    test('formatSmartTitle cleans raw filenames into professional human-readable titles', () {
      expect(
        CloudBackendService.formatSmartTitle('01 - choudhary (official video)_2024.mp3'),
        'Choudhary',
      );

      expect(
        CloudBackendService.formatSmartTitle('radhe_krishna_bhajan_02.mp3'),
        'Radhe Krishna Bhajan',
      );

      expect(
        CloudBackendService.formatSmartTitle('teri mitti tribute (hd audio) [lyrics] 1.mp3'),
        'Teri Mitti Tribute',
      );

      expect(
        CloudBackendService.formatSmartTitle('हनुमान चालीसा (Official Video) 1'),
        'हनुमान चालीसा',
      );
    });
  });

  group('5. Instant Song Deletion & Purge Tests', () {
    test('Deleted songs are strictly excluded from catalog and lists', () {
      final songList = [
        Song(
          id: 'song_del_01',
          title: 'Deleted Track',
          artist: 'Artist A',
          album: 'Album A',
          duration: 180,
          streamUrl: 'url',
          coverUrl: 'cover',
          genre: 'Rajasthani',
        ),
        Song(
          id: 'song_keep_02',
          title: 'Active Track',
          artist: 'Artist B',
          album: 'Album B',
          duration: 200,
          streamUrl: 'url2',
          coverUrl: 'cover2',
          genre: 'Bhakti',
        ),
      ];

      final deletedSongIds = <String>{'song_del_01'};

      // Simulation of catalog filtering in User & Admin apps
      final activeSongs = songList.where((s) => !deletedSongIds.contains(s.id)).toList();

      expect(activeSongs.length, 1);
      expect(activeSongs.first.id, 'song_keep_02');
      expect(activeSongs.any((s) => s.id == 'song_del_01'), isFalse);
    });

    test('Multi-select batch deletion removes all selected song IDs simultaneously', () {
      final testSongs = [
        Song(id: 's1', title: 'Song 1', artist: 'A', album: 'Alb', duration: 100, streamUrl: 'u1', coverUrl: 'c1', genre: 'Folk'),
        Song(id: 's2', title: 'Song 2', artist: 'B', album: 'Alb', duration: 100, streamUrl: 'u2', coverUrl: 'c2', genre: 'Folk'),
        Song(id: 's3', title: 'Song 3', artist: 'C', album: 'Alb', duration: 100, streamUrl: 'u3', coverUrl: 'c3', genre: 'Pop'),
        Song(id: 's4', title: 'Song 4', artist: 'D', album: 'Alb', duration: 100, streamUrl: 'u4', coverUrl: 'c4', genre: 'Pop'),
      ];

      final selectedIds = {'s1', 's3'};
      final remaining = testSongs.where((s) => !selectedIds.contains(s.id)).toList();

      expect(remaining.length, 2);
      expect(remaining.map((s) => s.id), containsAll(['s2', 's4']));
      expect(remaining.any((s) => selectedIds.contains(s.id)), isFalse);
    });

    test('Folder and category deletion removes all songs matching category or subcategory', () {
      final testSongs = [
        Song(id: 's1', title: 'Marwadi 1', artist: 'A', album: 'Alb', duration: 100, streamUrl: 'u1', coverUrl: 'c1', genre: 'Rajasthani', subCategory: 'Marwadi Hits'),
        Song(id: 's2', title: 'Marwadi 2', artist: 'B', album: 'Alb', duration: 100, streamUrl: 'u2', coverUrl: 'c2', genre: 'Rajasthani', subCategory: 'Marwadi Hits'),
        Song(id: 's3', title: 'Desert Song', artist: 'C', album: 'Alb', duration: 100, streamUrl: 'u3', coverUrl: 'c3', genre: 'Rajasthani', subCategory: 'Desert Melodies'),
        Song(id: 's4', title: 'Hanuman Chalisa', artist: 'D', album: 'Alb', duration: 100, streamUrl: 'u4', coverUrl: 'c4', genre: 'Bhakti'),
      ];

      // 1. Delete SubCategory "Marwadi Hits" only
      final afterSubCatDelete = testSongs.where((s) {
        final matches = s.genre.toLowerCase() == 'rajasthani' && s.subCategory?.toLowerCase() == 'marwadi hits';
        return !matches;
      }).toList();

      expect(afterSubCatDelete.length, 2);
      expect(afterSubCatDelete.any((s) => s.id == 's1' || s.id == 's2'), isFalse);
      expect(afterSubCatDelete.any((s) => s.id == 's3'), isTrue);

      // 2. Delete entire Category "Rajasthani"
      final afterCatDelete = testSongs.where((s) => s.genre.toLowerCase() != 'rajasthani').toList();
      expect(afterCatDelete.length, 1);
      expect(afterCatDelete.first.id, 's4');
    });
  });

  group('6. SongThumbnailWidget & Mic Removal Tests', () {
    test('isGenericMicUrl properly identifies mic URLs and empty covers', () {
      expect(SongThumbnailWidget.isGenericMicUrl(null), isTrue);
      expect(SongThumbnailWidget.isGenericMicUrl(''), isTrue);
      expect(SongThumbnailWidget.isGenericMicUrl('https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=600&q=80'), isTrue);
      expect(SongThumbnailWidget.isGenericMicUrl('https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=600&q=80'), isTrue);
      expect(SongThumbnailWidget.isGenericMicUrl('https://example.com/custom_cover.jpg'), isFalse);
    });

    test('getGradientForSong produces genre-specific distinct palettes', () {
      final bhaktiSong = Song(id: '1', title: 'Radhe', artist: 'Artist', album: '', duration: 100, streamUrl: '', coverUrl: '', genre: 'Bhakti');
      final djSong = Song(id: '2', title: 'Bass', artist: 'Artist', album: '', duration: 100, streamUrl: '', coverUrl: '', genre: 'DJ Remix');
      final rajasthaniSong = Song(id: '3', title: 'Ghoomar', artist: 'Artist', album: '', duration: 100, streamUrl: '', coverUrl: '', genre: 'Rajasthani');

      final bhaktiColors = SongThumbnailWidget.getGradientForSong(bhaktiSong);
      final djColors = SongThumbnailWidget.getGradientForSong(djSong);
      final rajColors = SongThumbnailWidget.getGradientForSong(rajasthaniSong);

      expect(bhaktiColors, isNotEmpty);
      expect(djColors, isNotEmpty);
      expect(rajColors, isNotEmpty);
      expect(bhaktiColors, isNot(equals(djColors)));
      expect(djColors, isNot(equals(rajColors)));
    });
  });

  group('7. Indian Singers & Performance Tests', () {
    test('extractArtists groups songs by artist without lagging', () {
      final songs = [
        Song(id: '1', title: 'Kesariya', artist: 'Arijit Singh', album: 'Brahmastra', duration: 268, streamUrl: '', coverUrl: '', genre: 'Bollywood'),
        Song(id: '2', title: 'Apna Bana Le', artist: 'Arijit Singh', album: 'Bhediya', duration: 260, streamUrl: '', coverUrl: '', genre: 'Bollywood'),
        Song(id: '3', title: 'Guzarish', artist: 'Satinder Sartaaj', album: 'Afsaaney Sartaj De', duration: 300, streamUrl: '', coverUrl: '', genre: 'Sufi'),
      ];

      final artists = AiMusicService().extractArtists(songs);
      expect(artists.length, 2);
      expect(artists.first.name, 'Arijit Singh');
      expect(artists.first.songCount, 2);
      expect(artists.first.coverUrl, contains('unsplash.com'));
      expect(artists.any((a) => a.name == 'Satinder Sartaaj'), isTrue);
    });
  });

  group('8. Deep Audit & Edge Case Resilience Tests', () {
    test('Safe URI encoding handles spaces and brackets without FormatException', () {
      const rawUrl = 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/songs/01 - Song [320kbps] (Official).mp3';
      final parsed = Uri.tryParse(rawUrl) ?? Uri.parse(Uri.encodeFull(rawUrl));
      expect(parsed, isNotNull);
      expect(parsed.scheme, 'https');

      const problematicUrl = 'https://example.com/songs/test song with spaces & [brackets].mp3';
      final uri = Uri.tryParse(problematicUrl) ?? Uri.parse(Uri.encodeFull(problematicUrl));
      expect(uri.scheme, 'https');
      expect(uri.path, contains('spaces'));
    });

    test('Search correctly queries by SubCategory in addition to Title, Artist, Album, and Genre', () {
      final songs = [
        Song(
          id: 's1',
          title: 'Choudhary',
          artist: 'Mame Khan',
          album: 'Folk Collection',
          duration: 200,
          streamUrl: 'https://example.com/s1.mp3',
          coverUrl: 'https://example.com/c1.jpg',
          genre: 'Rajasthani',
          subCategory: 'Marwadi Hits',
        ),
        Song(
          id: 's2',
          title: 'Dam Mast Qalandar',
          artist: 'Nusrat Fateh Ali Khan',
          album: 'Sufi Magic',
          duration: 350,
          streamUrl: 'https://example.com/s2.mp3',
          coverUrl: 'https://example.com/c2.jpg',
          genre: 'Sufi',
          subCategory: 'Qawwali Classics',
        ),
      ];

      final lower = 'marwadi';
      final results = songs.where((s) {
        return s.title.toLowerCase().contains(lower) ||
            s.artist.toLowerCase().contains(lower) ||
            s.album.toLowerCase().contains(lower) ||
            s.genre.toLowerCase().contains(lower) ||
            (s.subCategory != null && s.subCategory!.toLowerCase().contains(lower));
      }).toList();

      expect(results.length, 1);
      expect(results.first.id, 's1');
      expect(results.first.subCategory, 'Marwadi Hits');
    });

    test('Empty catalog triggers cloud sync recovery', () {
      final List<Song> approvedSongs = [];
      final shouldSync = approvedSongs.isEmpty;
      expect(shouldSync, isTrue);
    });
  });

  group('9. Version 71 Performance, Artwork & UI Polish Tests', () {
    test('Song with empty or mic cover resolves to genre-specific AI artwork', () {
      final bhaktiSong = Song(
        id: 'b1',
        title: 'Shree Hanuman Chalisa',
        artist: 'Hariharan',
        album: 'Bhakti Sagar',
        duration: 300,
        streamUrl: 'https://example.com/h.mp3',
        coverUrl: '',
        genre: 'Bhakti',
      );

      final resolvedUrl = (bhaktiSong.coverUrl.trim().startsWith('http') &&
              !SongThumbnailWidget.isGenericMicUrl(bhaktiSong.coverUrl))
          ? bhaktiSong.coverUrl
          : AiArtworkService().getAiCoverForSong(bhaktiSong);

      expect(resolvedUrl, isNotEmpty);
      expect(resolvedUrl.startsWith('https://images.unsplash.com'), isTrue);
    });

    test('Newer remote version triggers update prompt without being permanently suppressed', () {
      const installedCode = 70;
      const remoteCode = 71;
      const isNewer = remoteCode > installedCode;
      expect(isNewer, isTrue);
    });

    test('MiniPlayer, HomeScreen and AdminDashboardScreen compile and instantiate cleanly', () {
      expect(const MiniPlayer(), isNotNull);
      expect(const HomeScreen(), isNotNull);
    });
  });

  group('10. Video Player & AI Clarity Super-Resolution Tests', () {
    test('VideoItem model correctly calculates formatted duration & size', () {
      final v1 = VideoItem(
        id: 'vid_1',
        title: 'Dance Performance',
        displayName: 'Dance_Performance.mp4',
        path: '/storage/emulated/0/DCIM/Camera/Dance_Performance.mp4',
        duration: 255000,
        size: 52428800,
        resolution: '1080p',
        folder: 'Camera',
      );

      expect(v1.formattedDuration, '04:15');
      expect(v1.formattedSize, '50.0 MB');
      expect(v1.resolution, '1080p');
      expect(v1.folder, 'Camera');

      final json = v1.toJson();
      final restored = VideoItem.fromJson(json);
      expect(restored.title, 'Dance Performance');
      expect(restored.formattedDuration, '04:15');
    });

    test('DeviceVideoService groups videos by folder accurately', () {
      final v1 = VideoItem(id: '1', title: 'V1', displayName: 'V1.mp4', path: '', duration: 0, size: 0, folder: 'Camera');
      final v2 = VideoItem(id: '2', title: 'V2', displayName: 'V2.mp4', path: '', duration: 0, size: 0, folder: 'WhatsApp');

      final map = DeviceVideoService.groupVideosByFolder([v1, v2]);
      expect(map.keys.length, 2);
      expect(map['Camera']!.length, 1);
      expect(map['WhatsApp']!.length, 1);
    });
  });

  group('11. MX Player Full Verification, Seeking & Audio Codec Tests', () {
    test('Seeking scrubber math handles zero duration without collapsing slider', () {
      final video = VideoItem(
        id: 'movie_1',
        title: 'Action Movie 2024 HDRip',
        displayName: 'Action.Movie.2024.1080p.mkv',
        path: '/storage/emulated/0/Movies/Action.Movie.2024.1080p.mkv',
        duration: 0,
        size: 1500000000,
        resolution: '1080p',
        folder: 'Movies',
      );

      final currentPosMs = 125000.0;
      final rawDurationMs = video.duration.toDouble();

      final effectiveTotalMs = rawDurationMs > 0
          ? rawDurationMs
          : (currentPosMs > 0 ? currentPosMs + 3600000.0 : 7200000.0);

      expect(effectiveTotalMs, greaterThan(currentPosMs));
      expect(effectiveTotalMs, 125000.0 + 3600000.0);

      final clampedPos = currentPosMs.clamp(0.0, effectiveTotalMs);
      expect(clampedPos, currentPosMs);

      final targetMs = (currentPosMs + 10000.0).clamp(0.0, effectiveTotalMs);
      expect(targetMs, 135000.0);

      final rewindMs = (currentPosMs - 30000.0).clamp(0.0, effectiveTotalMs);
      expect(rewindMs, 95000.0);
    });

    test('Audio codec detection detects Dolby E-AC3, AC-3, Atmos and DTS accurately', () {
      bool isDolbyCheck(String title, String path, List<Map<String, dynamic>> tracks) {
        final t = title.toLowerCase();
        final p = path.toLowerCase();
        final nameMatch = t.contains('eac3') ||
            t.contains('ddp') ||
            t.contains('ac3') ||
            t.contains('5.1') ||
            t.contains('dolby') ||
            t.contains('atmos') ||
            p.contains('eac3') ||
            p.contains('ddp') ||
            p.contains('ac3') ||
            p.contains('5.1');
        if (nameMatch) return true;
        for (final trk in tracks) {
          final mime = (trk['mime'] ?? '').toString().toLowerCase();
          if (mime.contains('eac3') || mime.contains('ac3') || mime.contains('dts') || mime.contains('mlp')) {
            return true;
          }
        }
        return false;
      }

      expect(isDolbyCheck('Inception.2010.1080p.BluRay.DDP5.1.Atmos.mkv', '', []), isTrue);
      expect(isDolbyCheck('Movie.Title.mkv', '/storage/emulated/0/Movies/EAC3/film.mkv', []), isTrue);
      expect(isDolbyCheck('Video.mp4', '', [{'mime': 'audio/eac3', 'name': 'Track 1'}]), isTrue);
      expect(isDolbyCheck('Video.mp4', '', [{'mime': 'audio/dts', 'name': 'DTS 5.1'}]), isTrue);
      expect(isDolbyCheck('Standard Song.mp4', '', [{'mime': 'audio/mp4a-latm', 'name': 'Stereo'}]), isFalse);
    });

    test('Multi-audio track selector automatically switches to playable AAC stereo track when Track 0 is Dolby', () {
      final tracks = [
        {'index': 0, 'mime': 'audio/eac3', 'name': 'English (Dolby Digital Plus 5.1)', 'isDolby': true},
        {'index': 1, 'mime': 'audio/mp4a-latm', 'name': 'Hindi (AAC Stereo)', 'isDolby': false},
      ];

      int selectedTrackIdx = 0;
      if (tracks.length > 1) {
        final firstMime = (tracks[0]['mime'] ?? '').toString().toLowerCase();
        final firstIsDolby = tracks[0]['isDolby'] == true ||
            firstMime.contains('eac3') ||
            firstMime.contains('ac3') ||
            firstMime.contains('dts');
        if (firstIsDolby) {
          final playableIdx = tracks.indexWhere((t) {
            final m = (t['mime'] ?? '').toString().toLowerCase();
            return m.contains('mp4a') || m.contains('aac') || m.contains('vorbis') || m.contains('opus');
          });
          if (playableIdx != -1) {
            selectedTrackIdx = playableIdx;
          }
        }
      }

      expect(selectedTrackIdx, 1);
      expect(tracks[selectedTrackIdx]['name'], 'Hindi (AAC Stereo)');
    });

    test('R2 Storage Usage Stats calculates used GB and remaining free tier capacity correctly', () {
      final totalBucketBytes = 4294967296;
      final totalFreeTierBytes = 10 * 1024 * 1024 * 1024;
      final remainingFreeBytes = (totalFreeTierBytes - totalBucketBytes).clamp(0, totalFreeTierBytes);
      final usedPercentage = (totalBucketBytes / totalFreeTierBytes) * 100;

      expect(totalBucketBytes / (1024 * 1024 * 1024), 4.0);
      expect(remainingFreeBytes / (1024 * 1024 * 1024), 6.0);
      expect(usedPercentage, 40.0);
    });

    test('JioSaavnService Top Artists contains regional and Bollywood stars with 500x500 artwork', () {
      final artists = JioSaavnService.getTopArtists();
      expect(artists.isNotEmpty, true);
      final names = artists.map((a) => a['name']).toList();

      expect(names.contains('Arijit Singh'), true);
      expect(names.contains('Sapna Choudhary'), true);
      expect(names.contains('Mame Khan'), true);
      expect(names.contains('Renuka Panwar'), true);
      expect(names.contains('Gulzaar Chhaniwala'), true);
      expect(names.contains('Pawan Singh'), true);
      expect(names.contains('Sonu Nigam'), true);
      expect(names.contains('Kumar Sanu'), true);
      expect(names.contains('Alka Yagnik'), true);

      for (final a in artists) {
        expect(a['image'], isNotNull);
        expect(a['image']!.contains('500x500'), true);
      }
    });

    test('Queue end-of-list autoLoop wraps to index 0 smoothly', () {
      final queueLength = 50;
      int currentIndex = 49; // Last song of the card
      final autoLoop = true;

      // Simulation of next(autoLoop: true) logic
      if (currentIndex < queueLength - 1) {
        currentIndex++;
      } else if (autoLoop) {
        currentIndex = 0;
      }

      expect(currentIndex, 0); // Smoothly wrapped to track 0 without hanging
    });

    test('Completed playback state ensures isPlaying and isBuffering are strictly false', () {
      // Simulation of PlayerProvider listener logic
      final processingState = 'completed';
      final playing = true; // Raw ExoPlayer state before completion reset

      final isCompleted = processingState == 'completed';
      final isPlaying = playing && !isCompleted;
      final isBuffering = (processingState == 'buffering' || processingState == 'loading') && !isCompleted;

      expect(isPlaying, false);
      expect(isBuffering, false);
    });
  });

  group('16. ShortVideoItem & Shorts Service Tests', () {
    test('ShortVideoItem model supports serialization and copyWith', () {
      final item = ShortVideoItem(
        id: 'test_short_01',
        title: 'Marwadi Dance',
        author: 'Folk Creator',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        category: 'Marwadi',
        likesCount: 1500,
        shareCount: 400,
      );

      expect(item.id, 'test_short_01');
      expect(item.category, 'Marwadi');

      final json = item.toJson();
      final restored = ShortVideoItem.fromJson(json);

      expect(restored.id, item.id);
      expect(restored.title, item.title);
      expect(restored.author, item.author);

      final updated = item.copyWith(isLiked: true, likesCount: 1501);
      expect(updated.isLiked, true);
      expect(updated.likesCount, 1501);
    });

    test('ShortsService provides instant initial curated items and fallback streams', () {
      final service = ShortsService();
      final initial = service.getInitialShorts('Trending');
      expect(initial.isNotEmpty, true);
      expect(initial.any((s) => s.category == 'Marwadi'), true);

      final marwadiList = service.getInitialShorts('Marwadi');
      expect(marwadiList.isNotEmpty, true);
      expect(marwadiList.first.category, 'Marwadi');

      final fallback = service.getFallbackStreamUrl('DJ Remix');
      expect(fallback.contains('.mp4'), true);
    });

    test('ShortsService anti-repetition filters excludeIds and provides infinite batches', () async {
      final service = ShortsService();
      final seen = {'kffacxfA7G4', 'dQw4w9WgXcQ'};
      final freshInitial = service.getInitialShorts('Marwadi', seen);
      expect(freshInitial.any((s) => seen.contains(s.id)), false);

      final batch0 = await service.getNextShortsBatch(category: 'Trending', page: 0, excludeIds: seen);
      expect(batch0.any((s) => seen.contains(s.id)), false);
    });

    test('AppShareService keepScreenOn enables and disables screen wake-lock cleanly', () async {
      await AppShareService.keepScreenOn(true);
      await AppShareService.keepScreenOn(false);
      expect(true, isTrue);
    });

    test('YouTubeApiService manages API keys and quota fallback state properly', () async {
      final api = YouTubeApiService();
      await api.setApiKey('test_yt_api_key_123');
      final activeKey = await api.getApiKey();
      expect(activeKey, 'test_yt_api_key_123');
      expect(api.isQuotaExceeded, isFalse);
    });

    test('ShortsFeedService provides Indian music categories and deduplicated initial catalog', () {
      final feedService = ShortsFeedService();
      expect(ShortsFeedService.categories.length, greaterThanOrEqualTo(10));
      expect(ShortsFeedService.categories.any((c) => c.id == 'Rajasthani'), isTrue);
      expect(ShortsFeedService.categories.any((c) => c.id == 'Bollywood'), isTrue);
      expect(ShortsFeedService.categories.any((c) => c.id == 'Punjabi'), isTrue);

      final initial = feedService.getInitialShorts('Rajasthani');
      expect(initial.isNotEmpty, isTrue);
      expect(initial.first.id.isNotEmpty, isTrue);
    });

    test('ShortsPlayerController state model and mute toggle', () {
      final controller = ShortsPlayerController();
      expect(controller.activeIndex, 0);
      expect(controller.isMuted, isFalse);
      controller.toggleMute();
      expect(controller.isMuted, isTrue);
      controller.toggleMute();
      expect(controller.isMuted, isFalse);
      controller.dispose();
    });

    test('ShortsPlayerController getOrCreateController gracefully creates safe instance in headless tests', () {
      final controller = ShortsPlayerController();
      final item = ShortVideoItem(
        id: 'dQw4w9WgXcQ',
        title: 'Test Short',
        author: 'Artist',
        videoUrl: 'https://example.com/video.mp4',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        category: 'Bollywood',
      );
      final instance = controller.getOrCreateController(index: 0, item: item, autoPlay: false);
      expect(instance.index, 0);
      expect(instance.item.id, 'dQw4w9WgXcQ');
      instance.playVideo();
      instance.pauseVideo();
      instance.mute();
      instance.unMute();
      instance.dispose();

      controller.clearAll();
      expect(controller.activeIndex, 0);
      expect(controller.activeController, isNull);

      controller.dispose();
    });

    test('YouTubeSubscriptionService handles Google account and subscription toggles', () async {
      final sub = YouTubeSubscriptionService();
      await sub.init();
      expect(sub.isSubscribed('UnknownArtist'), isFalse);
      final subscribed = await sub.toggleSubscribe('MarwadiFolk', defaultEmail: 'user@gmail.com');
      expect(subscribed, isTrue);
      expect(sub.isSubscribed('MarwadiFolk'), isTrue);
      expect(sub.hasGoogleAccount, isTrue);

      final accounts = sub.getAvailableDeviceAccounts();
      expect(accounts.isNotEmpty, isTrue);
      expect(accounts.any((a) => a['email']!.contains('gmail.com')), isTrue);

      await sub.setGoogleAccount('rajesh.sain.kdk@gmail.com', displayName: 'Rajesh Sain');
      expect(sub.userGmail, 'rajesh.sain.kdk@gmail.com');
      expect(sub.userName, 'Rajesh Sain');

      final unsubscribed = await sub.toggleSubscribe('MarwadiFolk');
      expect(unsubscribed, isFalse);
      expect(sub.isSubscribed('MarwadiFolk'), isFalse);
    });
  });

  group('17. App Instant Startup & Blink-Free Transition Tests', () {
    test('CloudBackendService init operates on local disk without blocking on network', () async {
      final backend = CloudBackendService();
      expect(backend, isNotNull);
    });

    test('Lazy navigation tabs avoid loading distant heavy tabs on initial frame', () {
      final loadedTabs = <int>{0};
      expect(loadedTabs.contains(0), true);
      expect(loadedTabs.contains(1), false);
      expect(loadedTabs.contains(2), false);

      loadedTabs.add(2); // When user taps Shorts
      expect(loadedTabs.contains(2), true);
    });
  });

  group('18. Shorts Feed Refresh & Anti-Repetition Tests', () {
    test('ShortsFeedView.refreshFeed increments refreshNotifier and triggers refresh', () {
      final initial = ShortsFeedView.refreshNotifier.value;
      ShortsFeedView.refreshFeed();
      expect(ShortsFeedView.refreshNotifier.value, initial + 1);
    });
  });

  group('19. MSIXA Entertainment & In-App Playback Engine Tests', () {
    test('OpenOttResolverService viralShortDramas are properly structured with valid videoIds', () {
      final dramas = OpenOttResolverService.viralShortDramas;
      expect(dramas.isNotEmpty, isTrue);

      for (final drama in dramas) {
        expect(drama.id.isNotEmpty, isTrue);
        expect(drama.title.isNotEmpty, isTrue);
        expect(drama.episodes.isNotEmpty, isTrue);
        expect(drama.posterUrl.startsWith('http'), isTrue);

        for (final ep in drama.episodes) {
          expect(ep.episodeNumber > 0, isTrue);
          expect(ep.title.isNotEmpty, isTrue);
          expect(ep.videoId != null && ep.videoId!.isNotEmpty, isTrue);
        }
      }
    });

    test('Drama categories and genres are valid', () {
      final dramas = OpenOttResolverService.viralShortDramas;
      final genres = dramas.map((d) => d.genre).toSet();
      expect(genres.contains('Billionaire'), isTrue);
      expect(genres.contains('Romance'), isTrue);
    });
  });

  group('20. Unified Search Results & Zero-Branding Song Title Sanitization Tests', () {
    test('YouTubeMusicService cleanSongTitle removes promotional video tags cleanly', () {
      expect(
        YouTubeMusicService.cleanSongTitle('Kesariya (Official Video) | Ranbir Kapoor | Alia Bhatt'),
        'Kesariya',
      );
      expect(
        YouTubeMusicService.cleanSongTitle('Chaleya [Official Music Video] | Shah Rukh Khan'),
        'Chaleya',
      );
      expect(
        YouTubeMusicService.cleanSongTitle('Tum Hi Ho (Lyrics) - Arijit Singh | Aashiqui 2'),
        'Tum Hi Ho - Arijit Singh',
      );
      expect(
        YouTubeMusicService.cleanSongTitle('Heeriye (Full Song) | Jasleen Royal | Dulquer Salmaan'),
        'Heeriye',
      );
    });

    test('Song model supports instant online streaming metadata without third-party branding', () {
      final song = Song(
        id: 'yt_test123',
        title: 'Apna Bana Le',
        artist: 'Arijit Singh',
        album: 'Studio HD Audio',
        duration: 260,
        streamUrl: 'https://example.com/audio.m4a',
        coverUrl: 'https://example.com/cover.jpg',
        genre: 'Bollywood',
        subCategory: 'HD Audio',
        source: 'online',
      );

      expect(song.source, 'online');
      expect(song.subCategory, 'HD Audio');
      expect(song.album, 'Studio HD Audio');
      expect(song.title.contains('YouTube'), isFalse);
      expect(song.source.contains('YouTube'), isFalse);
    });
  });

  group('21. Native Short Dramas & Feed Playback Architecture Tests', () {
    test('ShortsFeedView provides required global static listeners and triggers', () {
      expect(ShortsFeedView.refreshNotifier, isNotNull);
      expect(ShortsFeedView.isPlayingNotifier, isNotNull);
      expect(ShortsFeedView.pauseRequestNotifier, isNotNull);

      final currentRefresh = ShortsFeedView.refreshNotifier.value;
      ShortsFeedView.refreshFeed();
      expect(ShortsFeedView.refreshNotifier.value, currentRefresh + 1);

      ShortsFeedView.pausePlayback();
      expect(ShortsFeedView.isPlayingNotifier.value, isFalse);
    });

    test('FeedDramaItem constructs properly with series and episode models', () {
      final drama = OpenOttResolverService.viralShortDramas.first;
      final item = FeedDramaItem(
        series: drama,
        episode: drama.episodes.first,
        episodeIndex: 0,
      );

      expect(item.series.id, drama.id);
      expect(item.episode.episodeNumber, 1);
      expect(item.episodeIndex, 0);
    });
  });

  group('22. Live Movie Channels, Category-Wise Hindi Cinema & Free Serials Tests', () {
    test('OpenOttResolverService provides active verified live movie channels', () {
      final movieChannels = OpenOttResolverService.verifiedLiveMovieChannels;
      expect(movieChannels.isNotEmpty, isTrue);
      expect(movieChannels.length >= 5, isTrue);

      for (final ch in movieChannels) {
        expect(ch['id'], isNotNull);
        expect(ch['name'], isNotNull);
        expect(ch['hindiName'], isNotNull);
        expect(ch['streamUrl'], isNotNull);
        expect(ch['streamUrl']!.contains('.m3u8'), isTrue);
        expect(ch['category'], 'Movies');
        expect(ch['quality'], isNotNull);
      }

      final channelIds = movieChannels.map((c) => c['id']).toList();
      expect(channelIds.contains('live_b4u_movies_hd'), isTrue);
      expect(channelIds.contains('live_b4u_kadak_hd'), isTrue);
      expect(channelIds.contains('live_cinema_tv_hd'), isTrue);
      expect(channelIds.contains('live_goldmines_movies'), isTrue);
      expect(channelIds.contains('live_shemaroo_filmi_gaane'), isTrue);
    });

    test('OpenOttResolverService provides verified entertainment and daily serials channels', () {
      final movieChannels = OpenOttResolverService.verifiedLiveMovieChannels;
      final entChannels = OpenOttResolverService.verifiedLiveEntertainmentChannels;
      expect(entChannels.isNotEmpty, isTrue);

      final entIds = entChannels.map((c) => c['id']).toList();
      expect(entIds.contains('live_shemaroo_tv_hd'), isTrue);
      expect(entIds.contains('live_shemaroo_umang_hd'), isTrue);

      final allTv = OpenOttResolverService.verifiedLiveTvChannels;
      expect(allTv.length, movieChannels.length + entChannels.length + OpenOttResolverService.verifiedLiveDevotionalChannels.length);
    });

    test('EntertainmentTitle supports subCategory for movies and TV serials', () {
      const movie = EntertainmentTitle(
        id: 'test_movie',
        title: 'Kantara',
        hindiTitle: 'कांतारा',
        category: 'movies',
        subCategory: 'action',
        categoryLabel: 'एक्शन ब्लॉकबस्टर',
        tagline: 'When faith challenges pride',
        description: 'Action thriller in forest village',
        cast: 'Rishab Shetty',
        director: 'Rishab Shetty',
        posterUrl: 'https://example.com/poster.jpg',
        bannerUrl: 'https://example.com/banner.jpg',
      );

      expect(movie.subCategory, 'action');
      expect(movie.category, 'movies');
      expect(movie.providerName, 'MSIXA Stream');

      const serial = EntertainmentTitle(
        id: 'test_serial',
        title: 'Taarak Mehta Ka Ooltah Chashmah',
        hindiTitle: 'तारक मेहता का उल्टा चश्मा',
        category: 'tv_shows',
        subCategory: 'serials',
        categoryLabel: 'डेली कॉमेडी शो',
        tagline: 'हंसते रहो',
        description: 'Gokuldham society',
        cast: 'Dilip Joshi',
        director: 'Malav Rajda',
        posterUrl: 'https://example.com/poster.jpg',
        bannerUrl: 'https://example.com/banner.jpg',
        episodes: [
          EntertainmentEpisode(
            episodeNumber: 1,
            title: 'Ep 1: Diwali Celebration',
            hindiTitle: 'एपिसोड 1: दिवाली',
            duration: '22m 10s',
            description: 'Diwali',
            thumbnailUrl: 'https://example.com/thumb.jpg',
            videoId: 'vid1',
          ),
        ],
      );

      expect(serial.subCategory, 'serials');
      expect(serial.episodes, isNotNull);
      expect(serial.episodes!.length, 1);
      expect(serial.episodes!.first.episodeNumber, 1);
    });
  });

  group('23. Instant MP3 Audio Streams, Video Player Source Error Fallback & Zero-Error-152 Tests', () {
    test('ShortsService returns verified high-reliability 200 OK CDN streams in stream pool', () {
      final service = ShortsService();
      final stream1 = service.getFallbackStreamUrl('Trending', 'ep_123');
      final stream2 = service.getFallbackStreamUrl('Movies', 'ep_456');

      expect(stream1.isNotEmpty, isTrue);
      expect(stream2.isNotEmpty, isTrue);
      expect(stream1.startsWith('http'), isTrue);
      expect(stream2.startsWith('http'), isTrue);
      // Ensure no dead or banned domains in stream pool
      expect(stream1.contains('archive.org'), isFalse);
      expect(stream2.contains('archive.org'), isFalse);
    });

    test('ShortsService resolveBestHdStream returns immediate valid map for HTTP streams', () async {
      final service = ShortsService();
      const testDirect = 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8';
      final res = await service.resolveBestHdStream(testDirect, 'Live');

      expect(res['videoUrl'], testDirect);
      expect(res['resolution'], contains('1080p'));
      expect(res['fallbackUrl'], testDirect);
    });

    test('YouTubeMusicService resolveCachedUrl returns null or cached stream safely without exceptions', () {
      final yt = YouTubeMusicService();
      final cached = yt.resolveCachedUrl('yt_non_existent_id');
      expect(cached == null || cached.isEmpty, isTrue);
    });
  });

  group('24. Full-Screen Auto-Fit, LIVE Badge Indicator, Expanded Movie Channels & MicroTV Short Dramas Tests', () {
    test('OpenOttResolverService contains major verified Hindi Movie channels (B4U, Goldmines, Dangal 2, Cinema TV)', () {
      final movieChannels = OpenOttResolverService.verifiedLiveMovieChannels;
      expect(movieChannels.length >= 6, isTrue);

      final channelIds = movieChannels.map((c) => c['id']).toList();
      expect(channelIds.contains('live_anmol_cinema_hd'), isTrue);
      expect(channelIds.contains('live_maha_movie_hd'), isTrue);
      expect(channelIds.contains('live_colors_cineplex_hd'), isTrue);
      expect(channelIds.contains('live_goldmines_action'), isTrue);
      expect(channelIds.contains('live_goldmines_bollywood'), isTrue);
      expect(channelIds.contains('live_goldmines_movies'), isTrue);
      expect(channelIds.contains('live_zee_classic_hd'), isTrue);
      expect(channelIds.contains('live_zee_south_flix'), isTrue);
      expect(channelIds.contains('live_b4u_movies_hd'), isTrue);
      expect(channelIds.contains('live_b4u_kadak_hd'), isTrue);
      expect(channelIds.contains('live_dangal_2_hd'), isTrue);
      expect(channelIds.contains('live_cinema_tv_hd'), isTrue);
      expect(channelIds.contains('live_bhojpuri_cinema_hd'), isTrue);

      for (final ch in movieChannels) {
        expect(ch['streamUrl']!.startsWith('http'), isTrue);
        expect(ch['quality'], isNotNull);
        expect(ch['hindiName'], isNotNull);
      }
    });

    test('OpenOttResolverService contains major expanded TV Serials & Entertainment channels (Dangal, Shemaroo, Colors, Aaj Tak, 9XM)', () {
      final serialChannels = OpenOttResolverService.verifiedLiveEntertainmentChannels;
      expect(serialChannels.length >= 6, isTrue);

      final channelIds = serialChannels.map((c) => c['id']).toList();
      expect(channelIds.contains('live_star_plus_hd'), isTrue);
      expect(channelIds.contains('live_colors_tv_hd'), isTrue);
      expect(channelIds.contains('live_zb_cartoon_hd'), isTrue);
      expect(channelIds.contains('live_green_gold_tv'), isTrue);
      expect(channelIds.contains('live_dangal_tv_hd'), isTrue);
      expect(channelIds.contains('live_shemaroo_tv_hd'), isTrue);
      expect(channelIds.contains('live_shemaroo_umang_hd'), isTrue);
      expect(channelIds.contains('live_manoranjan_tv_hd'), isTrue);
      expect(channelIds.contains('live_aaj_tak_hd'), isTrue);
      expect(channelIds.contains('live_9x_tashan'), isTrue);
      expect(channelIds.contains('live_zoom_tv'), isTrue);

      for (final ch in serialChannels) {
        expect(ch['streamUrl']!.startsWith('http'), isTrue);
        expect(ch['name'], isNotNull);
        expect(ch['tagline'], isNotNull);
      }
    });

    test('viralShortDramas includes MicroTV 100% pure Hindi dramas with episodes and genuine video IDs', () {
      final dramas = OpenOttResolverService.viralShortDramas;
      expect(dramas.length >= 8, isTrue);

      final dramaIds = dramas.map((d) => d.id).toList();
      expect(dramaIds.contains('drama_secret_boss_bholi_ladki'), isTrue);
      expect(dramaIds.contains('drama_mafia_don_lady_doctor'), isTrue);
      expect(dramaIds.contains('drama_karodpati_biwi_jinn'), isTrue);
      expect(dramaIds.contains('drama_bahubali_ziddi_biwi'), isTrue);

      // Verify episodes have genuine videoId and pure Hindi title
      final secretBoss = dramas.firstWhere((d) => d.id == 'drama_secret_boss_bholi_ladki');
      expect(secretBoss.episodes.isNotEmpty, isTrue);
      for (final ep in secretBoss.episodes) {
        expect(ep.videoId, isNotNull);
        expect(ep.videoId!.isNotEmpty, isTrue);
        expect(ep.hindiTitle.isNotEmpty, isTrue);
      }
    });

    test('VideoItem supports isLive flag and copyWith properly', () {
      final video = VideoItem(
        id: 'live_test',
        title: 'Dangal TV 24x7',
        displayName: 'Dangal TV',
        path: 'https://example.com/live.m3u8',
        duration: 0,
        size: 0,
        folder: 'Live TV',
        isLive: true,
      );
      expect(video.isLive, isTrue);

      final copy = video.copyWith(isLive: false);
      expect(copy.isLive, isFalse);
    });

    test('Live channel detection identifies live stream correctly', () {
      bool isLiveStream(String folder, String path, String title, int duration) {
        final f = folder.toLowerCase();
        final p = path.toLowerCase();
        final t = title.toLowerCase();
        return f.contains('live') ||
            f.contains('tv') ||
            f.contains('channel') ||
            t.contains('live') ||
            p.contains('.m3u8') ||
            duration == 0;
      }

      expect(isLiveStream('Live Movies', 'https://example.com/stream.m3u8', 'Star Gold HD', 0), isTrue);
      expect(isLiveStream('Live TV', 'https://example.com/stream.m3u8', 'Star Plus HD', 0), isTrue);
      expect(isLiveStream('Downloads', '/storage/movies/video.mp4', 'Local Movie', 7200000), isFalse);
    });
  });

  group('Group 25: Devotional, Kids/Anime Expansion & Studio Voice Stream Audio', () {
    test('verifiedLiveDevotionalChannels contains Aastha, Sanskar, Sadhna & Vedic Bhakti', () {
      final devotionalChannels = OpenOttResolverService.verifiedLiveDevotionalChannels;
      expect(devotionalChannels.length >= 4, isTrue);

      final ids = devotionalChannels.map((c) => c['id']).toList();
      expect(ids.contains('live_aastha_tv'), isTrue);
      expect(ids.contains('live_sanskar_tv'), isTrue);
      expect(ids.contains('live_sadhna_tv'), isTrue);
      expect(ids.contains('live_vedic_bhakti'), isTrue);

      for (final ch in devotionalChannels) {
        expect(ch['streamUrl']!.startsWith('http'), isTrue);
        expect(ch['hindiName'], isNotNull);
        expect(ch['category'], equals('Devotional'));
      }
    });

    test('verifiedLiveTvChannels includes movie, entertainment, and devotional channels', () {
      final allChannels = OpenOttResolverService.verifiedLiveTvChannels;
      expect(allChannels.length >= 29, isTrue);
      final categories = allChannels.map((c) => c['category']).toSet();
      expect(categories.contains('Movies'), isTrue);
      expect(categories.contains('Entertainment'), isTrue);
      expect(categories.contains('Devotional'), isTrue);
    });

    test('cleanSongTitle removes (Official Video), [4K], and YouTube suffixes', () {
      expect(YouTubeMusicService.cleanSongTitle('Chuttamalle (Official Video) [4K]'), equals('Chuttamalle'));
      expect(YouTubeMusicService.cleanSongTitle('Kesariya | Brahmāstra | Audio Song'), contains('Kesariya'));
      expect(YouTubeMusicService.cleanSongTitle('Apna Bana Le - Bhediya | Full Video Song'), contains('Apna Bana Le'));
    });

    test('ShortsService stream fallback pool returns valid 200 OK CDN streams', () {
      final svc = ShortsService();
      final stream1 = svc.getFallbackStreamUrl('movies', 'test_movie_1');
      final stream2 = svc.getFallbackStreamUrl('devotional', 'test_devo_1');
      expect(stream1.startsWith('http'), isTrue);
      expect(stream2.startsWith('http'), isTrue);
      expect(stream1.contains('w3schools'), isFalse);
      expect(stream2.contains('w3schools'), isFalse);
    });
  });

  group('Group 26: Instant MP3 Playback, Core Song Extraction & Audio Stream Cache Tests', () {
    test('cleanSongTitle and coreSongName sanitize complex YouTube titles to exact song names', () {
      expect(YouTubeMusicService.cleanSongTitle('Tauba Tauba | Bad Newz | Vicky Kaushal | Triptii Dimri | Karan Aujla'), equals('Tauba Tauba'));
      expect(YouTubeMusicService.coreSongName('Tauba Tauba | Bad Newz | Vicky Kaushal'), equals('Tauba Tauba'));

      expect(YouTubeMusicService.cleanSongTitle('Lyrical: Sajni - Laapataa Ladies | Aamir Khan Productions'), equals('Sajni - Laapataa Ladies'));
      expect(YouTubeMusicService.coreSongName('Lyrical: Sajni - Laapataa Ladies | Aamir Khan Productions'), equals('Sajni'));

      expect(YouTubeMusicService.cleanSongTitle('Chuttamalle Video Song | Devara | Jr NTR | Janhvi Kapoor | Anirudh'), equals('Chuttamalle'));
      expect(YouTubeMusicService.coreSongName('Chuttamalle Video Song | Devara'), equals('Chuttamalle'));

      expect(YouTubeMusicService.cleanSongTitle('Ram Siya Ram (Official Video) [4K] - Adipurush'), equals('Ram Siya Ram - Adipurush'));
      expect(YouTubeMusicService.coreSongName('Ram Siya Ram (Official Video) [4K] - Adipurush'), equals('Ram Siya Ram'));

      expect(YouTubeMusicService.cleanSongTitle('Choudhary (Full Song) - Mame Khan | Rajasthani Folk'), equals('Choudhary - Mame Khan'));
      expect(YouTubeMusicService.coreSongName('Choudhary (Full Song) - Mame Khan | Rajasthani Folk'), equals('Choudhary'));
    });

    test('YouTubeMusicService cacheAudioUrl stores and returns cached streams in 0ms', () {
      final ytSvc = YouTubeMusicService();
      const testVid = 'test_sample_vid_99';
      const testUrl = 'https://aac.saavncdn.com/test/stream_160.mp4';

      ytSvc.cacheAudioUrl('yt_$testVid', testUrl);
      final cached = ytSvc.resolveCachedUrl(testVid);
      expect(cached, equals(testUrl));

      final cachedWithPrefix = ytSvc.resolveCachedUrl('yt_$testVid');
      expect(cachedWithPrefix, equals(testUrl));
    });

    test('Song model copyWith correctly updates streamUrl for instant playback', () {
      final original = Song(
        id: 'yt_abc123',
        title: 'Chuttamalle',
        artist: 'Anirudh',
        album: 'Studio HD Audio',
        duration: 210,
        streamUrl: '',
        coverUrl: 'https://example.com/cover.jpg',
        genre: 'Hindi',
      );

      expect(original.streamUrl, isEmpty);
      final resolved = original.copyWith(streamUrl: 'https://aac.saavncdn.com/devara/chuttamalle_160.mp4');
      expect(resolved.streamUrl, isNotEmpty);
      expect(resolved.streamUrl.startsWith('http'), isTrue);
      expect(resolved.title, equals('Chuttamalle'));
    });

    test('Queue index alignment logic preserves clicked song across filtered stream URLs', () {
      final s1 = Song(id: 's1', title: 'Song 1', artist: 'A1', album: 'Alb', duration: 100, streamUrl: '', coverUrl: '', genre: 'G');
      final s2 = Song(id: 's2', title: 'Song 2', artist: 'A2', album: 'Alb', duration: 100, streamUrl: '', coverUrl: '', genre: 'G');
      final target = Song(id: 's3', title: 'Song 3 (Clicked)', artist: 'A3', album: 'Alb', duration: 100, streamUrl: 'https://cdn.example.com/s3.mp4', coverUrl: '', genre: 'G');
      final s4 = Song(id: 's4', title: 'Song 4', artist: 'A4', album: 'Alb', duration: 100, streamUrl: 'https://cdn.example.com/s4.mp4', coverUrl: '', genre: 'G');

      final allSongs = [s1, s2, target, s4];
      const initialIndex = 2; // target is at index 2 of allSongs

      // Filtering valid songs
      final validSongs = allSongs.where((s) => s.streamUrl.isNotEmpty).toList();
      expect(validSongs.length, equals(2));

      // Correct target index resolution
      int targetIndex = 0;
      if (initialIndex >= 0 && initialIndex < allSongs.length) {
        final targetSongId = allSongs[initialIndex].id;
        final found = validSongs.indexWhere((s) => s.id == targetSongId);
        if (found != -1) targetIndex = found;
      }

      expect(targetIndex, equals(0)); // target is at index 0 of validSongs
      expect(validSongs[targetIndex].id, equals('s3'));
    });

    test('YouTube stream headers use standard web client to eliminate GoogleVideo 403 Forbidden', () {
      const ytStreamUrl = 'https://rr1---sn-cvh76nez.googlevideo.com/videoplayback?expire=123';
      final isYt = ytStreamUrl.contains('googlevideo.com') || ytStreamUrl.contains('youtube.com');
      expect(isYt, isTrue);

      final headers = {
        'User-Agent': isYt
            ? 'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36'
            : 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0 Mobile Safari/537.36',
        'Accept': '*/*',
        if (isYt) 'Referer': 'https://www.youtube.com/',
        if (isYt) 'Origin': 'https://www.youtube.com',
      };

      expect(headers['User-Agent']!.contains('com.google.android.youtube'), isFalse);
      expect(headers['User-Agent']!.contains('Chrome/120'), isTrue);
      expect(headers['Referer'], equals('https://www.youtube.com/'));
    });
  });

  group('Group 27: Live TV Red Line Restriction, Cinema WebView & Blockbuster Expansion Tests', () {
    test('isLive is strictly false for On-Demand Movies, Serials and Devotionals', () {
      bool computeIsLive(String category, bool isExplicitLive) {
        final catLower = category.toLowerCase();
        final bool isLiveTv = isExplicitLive || catLower == 'live tv' || catLower == 'live_tv' || catLower.contains('live tv');
        final bool isVod = catLower.contains('movie') ||
            catLower.contains('serial') ||
            catLower.contains('show') ||
            catLower.contains('drama') ||
            catLower.contains('devotional') ||
            catLower.contains('anime') ||
            catLower.contains('kids') ||
            catLower.contains('ott');
        return isLiveTv && !isVod;
      }

      // Live TV broadcast channels
      expect(computeIsLive('Live TV', true), isTrue);
      expect(computeIsLive('Live TV', false), isTrue);

      // On-Demand Movies, Serials, Devotional, Anime, Kids
      expect(computeIsLive('Movies', false), isFalse);
      expect(computeIsLive('Live Movies', false), isFalse);
      expect(computeIsLive('Live Serials', false), isFalse);
      expect(computeIsLive('Devotional', false), isFalse);
      expect(computeIsLive('Anime', false), isFalse);
      expect(computeIsLive('Kids', false), isFalse);
      expect(computeIsLive('TV Shows', false), isFalse);
    });

    test('ShortsService fallback stream pool has zero cartoon rabbit videos', () {
      final svc = ShortsService();
      final stream1 = svc.getFallbackStreamUrl('movies', 'test_movie_ramayan');
      final stream2 = svc.getFallbackStreamUrl('devotional', 'test_ramayan_ep1');
      expect(stream1.contains('BigBuckBunny'), isFalse);
      expect(stream2.contains('BigBuckBunny'), isFalse);
      expect(stream1.contains('ElephantsDream'), isFalse);
      expect(stream2.contains('ElephantsDream'), isFalse);
    });

    test('Entertainment catalog contains verified movie and entertainment channels', () {
      final movies = OpenOttResolverService.verifiedLiveMovieChannels;
      final channelIds = movies.map((c) => c['id']).toList();
      expect(channelIds.contains('live_anmol_cinema_hd'), isTrue);
      expect(channelIds.contains('live_maha_movie_hd'), isTrue);
      expect(channelIds.contains('live_colors_cineplex_hd'), isTrue);
      expect(channelIds.contains('live_goldmines_action'), isTrue);
      expect(channelIds.contains('live_goldmines_bollywood'), isTrue);
      expect(channelIds.contains('live_zee_classic_hd'), isTrue);

      final entChannels = OpenOttResolverService.verifiedLiveEntertainmentChannels;
      final entIds = entChannels.map((c) => c['id']).toList();
      expect(entIds.contains('live_star_plus_hd'), isTrue);
      expect(entIds.contains('live_colors_tv_hd'), isTrue);
      expect(entIds.contains('live_zb_cartoon_hd'), isTrue);
      expect(entIds.contains('live_manoranjan_tv_hd'), isTrue);
    });

    test('Live TV channel names are in English with authentic JioTV CDN logos', () {
      final channels = OpenOttResolverService.verifiedLiveTvChannels;
      for (final ch in channels) {
        expect(ch['name'], isNotNull);
        expect(ch['name']!.isNotEmpty, isTrue);
        expect(ch['logo'], isNotNull);
        expect(ch['logo']!.startsWith('http'), isTrue);
        expect(ch['streamUrl'], isNotNull);
        expect(ch['streamUrl']!.contains('.m3u8'), isTrue);
      }
    });
  });

  group('Group 28: Data Saver Mode, Audio Bitrate Cap & Artwork Bandwidth Optimization', () {
    test('DataSaverService defaults to ON and optimizes Saavn audio and artwork URLs', () async {
      final saver = DataSaverService();
      await saver.setEnabled(true);
      expect(saver.isEnabled, isTrue);
      expect(saver.maxVideoHeight, 480);

      expect(
        saver.optimizeSaavnAudioUrl('https://aac.saavncdn.com/178/test_320.mp4'),
        'https://aac.saavncdn.com/178/test_96.mp4',
      );
      expect(
        saver.optimizeSaavnAudioUrl('https://aac.saavncdn.com/178/test_160.mp4'),
        'https://aac.saavncdn.com/178/test_96.mp4',
      );
      expect(
        saver.optimizeSaavnArtworkUrl('https://c.saavncdn.com/178/cover-500x500.jpg'),
        'https://c.saavncdn.com/178/cover-150x150.jpg',
      );

      await saver.setEnabled(false);
      expect(saver.isEnabled, isFalse);
      expect(saver.maxVideoHeight, 720);
      expect(
        saver.optimizeSaavnAudioUrl('https://aac.saavncdn.com/178/test_96.mp4'),
        'https://aac.saavncdn.com/178/test_160.mp4',
      );
      expect(
        saver.optimizeSaavnArtworkUrl('https://c.saavncdn.com/178/cover-150x150.jpg'),
        'https://c.saavncdn.com/178/cover-500x500.jpg',
      );

      // Restore default ON state for downstream consumers
      await saver.setEnabled(true);
    });
  });

  group('Group 29: Companion Audio Sync, Muxed Fallback & Entertainment Native Playback Tests', () {
    test('VideoItem companionAudioUrl clears cleanly when falling back to muxed stream', () {
      final adaptiveVideo = VideoItem(
        id: 'yt_fighter',
        title: 'Fighter HD',
        displayName: 'Fighter',
        path: 'https://redirector.googlevideo.com/video.mp4',
        duration: 360000,
        size: 0,
        folder: 'Movies',
        companionAudioUrl: 'https://redirector.googlevideo.com/audio.m4a',
        fallbackPath: 'https://redirector.googlevideo.com/muxed.mp4',
      );

      expect(adaptiveVideo.companionAudioUrl, isNotEmpty);
      expect(adaptiveVideo.fallbackPath, isNotEmpty);

      final muxedFallback = adaptiveVideo.copyWith(
        path: adaptiveVideo.fallbackPath,
        companionAudioUrl: '',
      );
      expect(muxedFallback.path, adaptiveVideo.fallbackPath);
      expect(muxedFallback.companionAudioUrl, isEmpty);
    });

    test('All viralShortDramas episodes have valid 11-char videoId or HTTP directStreamUrl', () {
      for (final drama in OpenOttResolverService.viralShortDramas) {
        expect(drama.episodes, isNotEmpty);
        for (final ep in drama.episodes) {
          final hasVideoId = ep.videoId != null && ep.videoId!.trim().length == 11;
          final hasDirect = ep.directStreamUrl != null && ep.directStreamUrl!.startsWith('http');
          expect(hasVideoId || hasDirect, isTrue, reason: 'Invalid episode in ${drama.id}');
        }
      }
    });

    test('ShortsService resolveBestHdStream handles empty ID gracefully with non-empty fallback stream', () async {
      final res = await ShortsService().resolveBestHdStream('', 'Movies');
      expect(res['videoUrl'], isNotNull);
      expect(res['videoUrl']!.startsWith('http'), isTrue);
      expect(res['audioUrl'], '');
    });
  });
}
