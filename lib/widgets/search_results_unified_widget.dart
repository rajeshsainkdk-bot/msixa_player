import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/album.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';
import '../screens/album_detail_screen.dart';
import '../services/language_service.dart';
import '../theme/app_colors.dart';
import 'song_list_tile.dart';
import 'song_thumbnail_widget.dart';

/// Shared Search Results Widget for both HomeScreen Discover and SearchScreen.
/// Displays:
/// 1. Matching Albums (tap to open full album & play all tracks)
/// 2. 320kbps Online / Device Songs
/// 3. YouTube Songs • Instant MP3 Player & Converter
class SearchResultsUnifiedWidget extends StatefulWidget {
  final String query;
  final bool isOnline;
  final bool shrinkWrap;

  const SearchResultsUnifiedWidget({
    Key? key,
    required this.query,
    required this.isOnline,
    this.shrinkWrap = false,
  }) : super(key: key);

  @override
  State<SearchResultsUnifiedWidget> createState() => _SearchResultsUnifiedWidgetState();
}

class _SearchResultsUnifiedWidgetState extends State<SearchResultsUnifiedWidget> {
  final Map<String, double> _mp3Progress = {};
  final Set<String> _savedYtIds = {};
  String? _loadingYtPlayId;

  Future<void> _playYouTubeSong(PlayerProvider provider, Song ytSong) async {
    if (_loadingYtPlayId == ytSong.id) return;
    setState(() => _loadingYtPlayId = ytSong.id);
    try {
      await provider.playSong(ytSong, searchQuery: widget.query);
    } finally {
      if (mounted) setState(() => _loadingYtPlayId = null);
    }
  }

  Future<void> _convertAndSaveMp3(PlayerProvider provider, Song ytSong) async {
    if (_mp3Progress.containsKey(ytSong.id)) return;
    setState(() => _mp3Progress[ytSong.id] = 0.05);

    final saved = await provider.downloadYouTubeMp3(
      ytSong,
      onProgress: (p) {
        if (mounted) {
          setState(() => _mp3Progress[ytSong.id] = p.clamp(0.05, 0.99));
        }
      },
    );

    if (!mounted) return;
    setState(() {
      _mp3Progress.remove(ytSong.id);
      if (saved != null) _savedYtIds.add(ytSong.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: saved != null ? const Color(0xFF10B981) : Colors.redAccent,
        content: Text(
          saved != null
              ? 'MP3 Saved to Library: ${saved.title}'
              : 'Could not convert this track. Try playing online!',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PlayerProvider>(context);
    final lang = LanguageService();
    final isOnline = widget.isOnline;

    final List<Song> songs = isOnline ? provider.onlineSearchResults : provider.searchResults;
    final List<Album> albums = isOnline ? provider.onlineAlbumSearchResults : provider.localAlbumSearchResults;
    final List<Song> ytSongs = isOnline ? provider.youtubeSearchResults : const [];
    final bool isLoading = isOnline ? provider.isSearchingOnline : provider.isSearching;

    if (isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.accentCyan),
              SizedBox(height: 12),
              Text(
                'Searching Songs, Albums & YouTube MP3...',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    if (songs.isEmpty && albums.isEmpty && ytSongs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(
              isOnline ? Icons.music_off_rounded : Icons.folder_off_rounded,
              size: 48,
              color: Colors.white30,
            ),
            const SizedBox(height: 12),
            Text(
              lang.isHindi
                  ? '"${widget.query}" के लिए कोई परिणाम नहीं मिला'
                  : 'No songs or albums found for "${widget.query}"',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              lang.isHindi
                  ? 'कृपया दूसरा गाना, एल्बम या गायक खोजें'
                  : 'Try searching another song, album, or artist name',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            if (!isOnline) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGreen,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.sd_storage_rounded, size: 16),
                label: Text(lang.isHindi ? 'फ़ोन स्टोरेज स्कैन करें' : 'Scan Device Audio'),
                onPressed: () => provider.scanDeviceSongs(),
              ),
            ],
          ],
        ),
      );
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. MATCHING ALBUMS CAROUSEL
        if (albums.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(Icons.album_rounded, color: Color(0xFFFFB300), size: 18),
                const SizedBox(width: 6),
                Text(
                  lang.isHindi ? 'एल्बम (${albums.length})' : 'Matching Albums (${albums.length})',
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 182,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: albums.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final album = albums[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album)),
                    );
                  },
                  child: SizedBox(
                    width: 125,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 125,
                          height: 125,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withOpacity(0.1)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: album.coverUrl.startsWith('http')
                                ? CachedNetworkImage(
                                    imageUrl: album.coverUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => Container(color: const Color(0xFF131A2A)),
                                    errorWidget: (_, __, ___) => _albumFallbackBox(),
                                  )
                                : (album.songs.isNotEmpty
                                    ? SongThumbnailWidget(song: album.songs.first, size: 125, borderRadius: 14)
                                    : _albumFallbackBox()),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          album.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${album.year != null && album.year!.isNotEmpty ? "${album.year} • " : ""}${album.songCount} ${lang.isHindi ? "गाने" : "Tracks"}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2. YOUTUBE INSTANT MP3 CONVERTER & PLAYBACK RESULTS
        if (ytSongs.isNotEmpty) ...[
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF0033).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFF0033).withOpacity(0.5)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_rounded, color: Color(0xFFFF4081), size: 13),
                    SizedBox(width: 3),
                    Text(
                      'YT INSTANT MP3',
                      style: TextStyle(color: Color(0xFFFF4081), fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lang.isHindi
                      ? 'YouTube गाने • सीधे MP3 चलाएं या सेव करें (${ytSongs.length})'
                      : 'YouTube Songs • Instant MP3 Play & Save (${ytSongs.length})',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ytSongs.length > 8 ? 8 : ytSongs.length,
            itemBuilder: (context, index) {
              final yt = ytSongs[index];
              final isCurrent = provider.currentSong?.id == yt.id;
              final isResolving = _loadingYtPlayId == yt.id;
              final dlProgress = _mp3Progress[yt.id];
              final isSaved = _savedYtIds.contains(yt.id);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isCurrent ? const Color(0xFF142238) : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isCurrent ? AppColors.accentCyan.withOpacity(0.6) : Colors.white.withOpacity(0.06),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: yt.coverUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: const Color(0xFF141C2E)),
                            errorWidget: (_, __, ___) => const Icon(Icons.music_note_rounded, color: Colors.white30),
                          ),
                          if (isResolving)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentCyan),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  title: Text(
                    yt.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCurrent ? AppColors.accentCyan : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${yt.artist} • ${yt.formattedDuration} • Instant MP3',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dlProgress != null)
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            value: dlProgress,
                            strokeWidth: 2.5,
                            color: const Color(0xFF10B981),
                          ),
                        )
                      else
                        IconButton(
                          icon: Icon(
                            isSaved ? Icons.check_circle_rounded : Icons.download_for_offline_rounded,
                            color: isSaved ? const Color(0xFF10B981) : Colors.white70,
                            size: 22,
                          ),
                          tooltip: 'Convert & Save MP3',
                          onPressed: () => _convertAndSaveMp3(provider, yt),
                        ),
                      IconButton(
                        icon: Icon(
                          isCurrent && provider.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                          color: AppColors.accentCyan,
                          size: 30,
                        ),
                        onPressed: () => _playYouTubeSong(provider, yt),
                      ),
                    ],
                  ),
                  onTap: () => _playYouTubeSong(provider, yt),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
        ],

        // 3. ONLINE 320KBPS / LIBRARY SONGS
        if (songs.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${lang.isHindi ? (isOnline ? "ऑनलाइन गाने (320k HD)" : "लाइब्रेरी गाने") : (isOnline ? "Online Songs (320k HD)" : "Library Songs")} (${songs.length})',
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: Text(
                  lang.isHindi ? 'सभी चलाएं' : 'Play All',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                ),
                onPressed: () => provider.playSong(songs.first, queueContext: songs, searchQuery: widget.query),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              final isCurrent = provider.currentSong?.id == song.id;
              final playCount = provider.getPlayCount(song.id);

              return SongListTile(
                song: song,
                isCurrent: isCurrent,
                rank: index + 1,
                playCount: playCount,
                onTap: () => provider.playSong(song, queueContext: songs, searchQuery: widget.query),
              );
            },
          ),
        ],
      ],
    );

    if (widget.shrinkWrap) return content;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      child: content,
    );
  }

  Widget _albumFallbackBox() {
    return Container(
      color: const Color(0xFF141C2E),
      child: const Center(
        child: Icon(Icons.album_rounded, color: AppColors.accentCyan, size: 42),
      ),
    );
  }
}
