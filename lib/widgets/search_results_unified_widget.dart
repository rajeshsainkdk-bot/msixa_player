import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/album.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';
import '../screens/album_detail_screen.dart';
import '../services/language_service.dart';
import '../theme/app_colors.dart';
import 'song_thumbnail_widget.dart';

/// Shared Search Results Widget for both HomeScreen Discover and SearchScreen.
/// Displays:
/// 1. Matching Albums Carousel (tap to open full album & play all tracks)
/// 2. Single Unified Common List of Songs (Device + Online HD Audio)
/// - Zero third-party branding
/// - Zero download prompts (Direct Instant MP3 Playback on tap)
/// - Full thumbnail artwork, clean title/artist, favorite toggle & instant play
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
  String? _resolvingSongId;

  Future<void> _playSongDirectly(PlayerProvider provider, Song song, List<Song> queue) async {
    if (_resolvingSongId == song.id) return;
    if (song.streamUrl.isEmpty) {
      setState(() => _resolvingSongId = song.id);
    }
    try {
      await provider.playSong(song, queueContext: queue, searchQuery: widget.query);
    } finally {
      if (mounted) setState(() => _resolvingSongId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PlayerProvider>(context);
    final lang = LanguageService();
    final isOnline = widget.isOnline;

    final List<Song> localSongs = provider.searchResults;
    final List<Song> onlineSongs = isOnline ? provider.onlineSearchResults : const [];
    final List<Song> onlineStreamSongs = isOnline ? provider.youtubeSearchResults : const [];
    final List<Album> albums = isOnline ? provider.onlineAlbumSearchResults : provider.localAlbumSearchResults;
    final bool isLoading = isOnline ? provider.isSearchingOnline : provider.isSearching;

    // Build ONE single, unified, deduplicated list of songs
    final List<Song> allSongs = [];
    final Set<String> seenKeys = {};

    void addSongIfUnique(Song s) {
      final key = '${s.title.toLowerCase().trim()}_${s.artist.toLowerCase().trim().split(' ').first}';
      if (seenKeys.add(key)) {
        allSongs.add(s);
      }
    }

    // Prioritize local device tracks, then online master tracks, then online stream tracks
    for (final s in localSongs) {
      addSongIfUnique(s);
    }
    for (final s in onlineSongs) {
      addSongIfUnique(s);
    }
    for (final s in onlineStreamSongs) {
      addSongIfUnique(s);
    }

    if (isLoading && allSongs.isEmpty) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.accentCyan),
              const SizedBox(height: 12),
              Text(
                lang.isHindi ? 'गाने व एल्बम खोजे जा रहे हैं...' : 'Searching Songs & Albums...',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    if (allSongs.isEmpty && albums.isEmpty) {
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
                  ? '"${widget.query}" के लिए कोई गाना नहीं मिला'
                  : 'No songs found for "${widget.query}"',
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
                                    memCacheWidth: 250,
                                    maxWidthDiskCache: 320,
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

        // 2. ONE UNIFIED COMMON LIST OF ALL MATCHING SONGS
        if (allSongs.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lang.isHindi ? 'गाने (${allSongs.length})' : 'Songs (${allSongs.length})',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(
                  lang.isHindi ? 'सभी चलाएं' : 'Play All',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                onPressed: () => _playSongDirectly(provider, allSongs.first, allSongs),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allSongs.length,
            itemBuilder: (context, index) {
              final song = allSongs[index];
              final isCurrent = provider.currentSong?.id == song.id;
              final isResolving = _resolvingSongId == song.id;
              final isPlaying = isCurrent && provider.isPlaying;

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
                          if (song.coverUrl.isNotEmpty && song.coverUrl.startsWith('http'))
                            CachedNetworkImage(
                              imageUrl: song.coverUrl,
                              fit: BoxFit.cover,
                              memCacheWidth: 160,
                              maxWidthDiskCache: 200,
                              placeholder: (_, __) => Container(color: const Color(0xFF141C2E)),
                              errorWidget: (_, __, ___) => _songFallbackCover(),
                            )
                          else
                            SongThumbnailWidget(
                              song: song,
                              size: 50,
                              borderRadius: 10,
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
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCurrent ? AppColors.accentCyan : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    '${song.artist.isNotEmpty ? song.artist : (song.album.isNotEmpty ? song.album : "Studio Audio")} • ${song.formattedDuration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Heart favorite toggle
                      IconButton(
                        icon: Icon(
                          song.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: song.isFavorite ? const Color(0xFFFF2A6D) : Colors.white38,
                          size: 20,
                        ),
                        onPressed: () => provider.toggleFavorite(song),
                      ),
                      // Direct instant play button
                      IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                          color: AppColors.accentCyan,
                          size: 32,
                        ),
                        onPressed: () => _playSongDirectly(provider, song, allSongs),
                      ),
                    ],
                  ),
                  onTap: () => _playSongDirectly(provider, song, allSongs),
                ),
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

  Widget _songFallbackCover() {
    return Container(
      color: const Color(0xFF141C2E),
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.white30, size: 24),
      ),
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
