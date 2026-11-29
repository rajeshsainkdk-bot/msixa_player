import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/album.dart';
import '../models/song.dart';
import '../providers/player_provider.dart';
import '../services/jiosaavn_service.dart';
import '../theme/app_colors.dart';
import '../widgets/song_list_tile.dart';
import '../widgets/song_thumbnail_widget.dart';
import '../widgets/mini_player.dart';
import '../services/language_service.dart';

class AlbumDetailScreen extends StatefulWidget {
  final Album album;

  const AlbumDetailScreen({
    Key? key,
    required this.album,
  }) : super(key: key);

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  late List<Song> _songs;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _songs = List.from(widget.album.songs);
    if (_songs.isEmpty && widget.album.id.startsWith('saavn_alb_')) {
      _loadOnlineAlbumTracks();
    }
  }

  Future<void> _loadOnlineAlbumTracks() async {
    setState(() => _isLoading = true);
    final loaded = await JioSaavnService().getAlbumSongs(
      widget.album.id,
      albumTitle: widget.album.title,
    );
    if (mounted) {
      setState(() {
        _songs = loaded;
        _isLoading = false;
      });
    }
  }

  String _formatDuration(List<Song> songs) {
    if (songs.isEmpty) return widget.album.formattedTotalDuration;
    final totalSec = songs.fold(0, (sum, s) => sum + s.duration);
    final minutes = totalSec ~/ 60;
    if (minutes >= 60) {
      return '${minutes ~/ 60}h ${minutes % 60}m';
    }
    return '$minutes mins';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PlayerProvider>(context);
    final lang = LanguageService();
    final album = widget.album;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const MiniPlayer(),
      body: CustomScrollView(
        slivers: [
          // Album Header with Vinyl Disc Art
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.surface,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                album.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1E1B4B),
                          AppColors.background,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 40),
                      child: Hero(
                        tag: 'album_art_${album.id}',
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentCyan.withOpacity(0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _songs.isNotEmpty
                                ? SongThumbnailWidget(
                                    song: _songs.first,
                                    size: 140,
                                    borderRadius: 20,
                                  )
                                : (album.coverUrl.startsWith('http')
                                    ? CachedNetworkImage(
                                        imageUrl: album.coverUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => Container(color: const Color(0xFF131A2A)),
                                        errorWidget: (_, __, ___) => Container(color: const Color(0xFF131A2A)),
                                      )
                                    : Container(color: const Color(0xFF131A2A))),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.background,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Metadata & Controls
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          album.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.accentCyan,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• ${_songs.isNotEmpty ? _songs.length : album.songCount} ${lang.isHindi ? "गाने" : "Tracks"} • ${_formatDuration(_songs)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentCyan,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: Text(
                            lang.isHindi ? 'एल्बम चलाएं' : 'Play Album',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          onPressed: _songs.isEmpty
                              ? null
                              : () {
                                  provider.playSong(_songs.first, queueContext: _songs, searchQuery: album.title);
                                },
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                        ),
                        icon: const Icon(Icons.shuffle_rounded, color: AppColors.accentCyan, size: 20),
                        tooltip: 'Shuffle',
                        onPressed: _songs.isEmpty
                            ? null
                            : () {
                                final shuffled = List<Song>.from(_songs)..shuffle();
                                provider.playSong(shuffled.first, queueContext: shuffled, searchQuery: album.title);
                              },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    lang.isHindi ? 'ट्रैक सूची (Tracks)' : 'Tracklist',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator(color: AppColors.accentCyan)),
              ),
            )
          else if (_songs.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    lang.isHindi ? 'एल्बम में कोई गाना उपलब्ध नहीं' : 'No tracks available in this album',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              ),
            )
          else
            // Tracklist
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final song = _songs[index];
                    final isCurrent = provider.currentSong?.id == song.id;

                    return SongListTile(
                      song: song,
                      isCurrent: isCurrent,
                      onTap: () => provider.playSong(song, queueContext: _songs, searchQuery: album.title),
                    );
                  },
                  childCount: _songs.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 120),
          ),
        ],
      ),
    );
  }
}
