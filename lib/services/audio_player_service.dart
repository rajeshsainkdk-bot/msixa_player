import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../models/song.dart';
import 'data_saver_service.dart';

enum RepeatMode { off, all, one }

class AudioPlayerService {
  // Singleton pattern to guarantee only ONE AudioPlayer instance across the entire app
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  factory AudioPlayerService() => _instance;
  AudioPlayerService._internal() {
    _initListener();
  }

  // Compact ExoPlayer buffer (15s / 512KB max instead of 50s default) so skipping songs never wastes mobile data
  final AudioPlayer _player = AudioPlayer(
    audioLoadConfiguration: const AudioLoadConfiguration(
      androidLoadControl: AndroidLoadControl(
        minBufferDuration: Duration(seconds: 6),
        maxBufferDuration: Duration(seconds: 15),
        bufferForPlaybackDuration: Duration(milliseconds: 1200),
        bufferForPlaybackAfterRebufferDuration: Duration(milliseconds: 2500),
        targetBufferBytes: 512 * 1024,
        prioritizeTimeOverSizeThresholds: false,
      ),
    ),
  );

  Song? _currentSong;
  List<Song> _queue = [];
  int _currentIndex = -1;
  RepeatMode _repeatMode = RepeatMode.off;
  bool _isShuffle = false;
  List<int> _shuffleIndices = [];

  // Concurrency token to cancel previous loading operations and prevent two songs playing at once
  int _sessionToken = 0;

  // Expose streams
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<int?> get currentIndexStream => _player.currentIndexStream;

  Song? get currentSong => _currentSong;
  List<Song> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  bool get isPlaying => _player.playing;
  RepeatMode get repeatMode => _repeatMode;
  bool get isShuffle => _isShuffle;
  double get speed => _player.speed;
  double get volume => _player.volume;

  void _initListener() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handlePlaybackCompleted();
      }
    });

    _player.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace st) {
        debugPrint('AudioPlayerService playbackEvent error: $e');
        if (_queue.length > 1) {
          next(autoLoop: true);
        }
      },
    );

    // Synchronize UI when user changes song via system notification bar next/prev buttons
    _player.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < _queue.length) {
        _currentIndex = index;
        _currentSong = _queue[index];
      }
    });
  }

  void _handlePlaybackCompleted() {
    if (_repeatMode == RepeatMode.one) {
      _player.seek(Duration.zero);
      _player.play();
    } else {
      next(autoLoop: true);
    }
  }

  AudioSource _createAudioSource(Song song) {
    Uri? artUri;
    if (song.displayCoverUrl.startsWith('http')) {
      artUri = Uri.tryParse(song.displayCoverUrl);
    }

    final mediaItem = MediaItem(
      id: song.id,
      album: song.album,
      title: song.title,
      artist: song.artist,
      artUri: artUri,
    );

    // 1. Asset audio bundled in APK
    if (song.streamUrl.startsWith('assets/')) {
      return AudioSource.asset(song.streamUrl, tag: mediaItem);
    }
    // 2. Online streaming URL with optimized bitrate & headers (zero 403 blocks, zero Opus mute)
    if (song.streamUrl.startsWith('http://') || song.streamUrl.startsWith('https://')) {
      final optimizedUrl = song.streamUrl.contains('saavncdn.com')
          ? DataSaverService().optimizeSaavnAudioUrl(song.streamUrl)
          : song.streamUrl;
      final safeUri = Uri.tryParse(optimizedUrl) ?? Uri.parse(Uri.encodeFull(optimizedUrl));
      final isYt = optimizedUrl.contains('googlevideo.com') || optimizedUrl.contains('youtube.com');
      return AudioSource.uri(
        safeUri,
        headers: {
          'User-Agent': isYt
              ? 'Mozilla/5.0 (Linux; Android 13; SM-G998B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36'
              : 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0 Mobile Safari/537.36',
          'Accept': '*/*',
        },
        tag: mediaItem,
      );
    }
    // 3. Android Content Provider (Device storage)
    if (song.streamUrl.startsWith('content://')) {
      final safeUri = Uri.tryParse(song.streamUrl) ?? Uri.parse(song.streamUrl);
      return AudioSource.uri(safeUri, tag: mediaItem);
    }
    // 4. File Path (Device storage file)
    if (song.streamUrl.startsWith('file://')) {
      final cleanPath = song.streamUrl.replaceFirst('file://', '');
      return AudioSource.file(cleanPath, tag: mediaItem);
    }
    return AudioSource.file(song.streamUrl, tag: mediaItem);
  }

  Future<void> setQueue(List<Song> songs, {int initialIndex = 0}) async {
    final currentToken = ++_sessionToken;

    final validSongs = songs.where((s) => s.streamUrl.isNotEmpty).toList();
    if (validSongs.isEmpty) return;

    // Locate target song ID in filtered valid queue to guarantee accurate index
    int targetIndex = 0;
    if (initialIndex >= 0 && initialIndex < songs.length) {
      final targetSongId = songs[initialIndex].id;
      final found = validSongs.indexWhere((s) => s.id == targetSongId);
      if (found != -1) {
        targetIndex = found;
      }
    }

    // Check if the current queue already matches the requested songs
    final bool isSameQueue = _queue.isNotEmpty &&
        _queue.length == validSongs.length &&
        _queue.first.id == validSongs.first.id &&
        _queue.last.id == validSongs.last.id;

    if (isSameQueue && _player.audioSource is ConcatenatingAudioSource) {
      _currentIndex = targetIndex.clamp(0, _queue.length - 1);
      _currentSong = _queue[_currentIndex];
      try {
        await _player.seek(Duration.zero, index: _currentIndex);
        await _player.play();
        return;
      } catch (e) {
        debugPrint('Seek in existing queue failed: $e, rebuilding source');
      }
    }

    _queue = List.from(validSongs);
    _currentIndex = targetIndex.clamp(0, _queue.isNotEmpty ? _queue.length - 1 : 0);
    if (_isShuffle) {
      _generateShuffleIndices();
    }

    _currentSong = _queue[_currentIndex];

    try {
      // Pause smoothly to release audio focus; DO NOT call stop() to avoid destroying ExoPlayer pipeline
      try {
        await _player.pause();
      } catch (_) {}
      if (currentToken != _sessionToken) return;

      final playlist = ConcatenatingAudioSource(
        useLazyPreparation: true,
        children: _queue.map((s) => _createAudioSource(s)).toList(),
      );

      await _player.setAudioSource(
        playlist,
        initialIndex: _currentIndex,
        preload: false,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw TimeoutException('Playlist load timed out'),
      );
      if (currentToken != _sessionToken) return;

      await _player.play();
    } catch (e) {
      debugPrint('setQueue error: $e, falling back to direct playSong');
      if (currentToken == _sessionToken) {
        await playSong(_queue[_currentIndex]);
      }
    }
  }

  Future<void> playSong(Song song) async {
    if (song.streamUrl.isEmpty) {
      debugPrint('playSong: streamUrl is empty for ${song.title}');
      return;
    }
    final currentToken = ++_sessionToken;

    try {
      _currentSong = song;

      final idx = _queue.indexWhere((s) => s.id == song.id);
      if (idx != -1 && _player.audioSource is ConcatenatingAudioSource) {
        _currentIndex = idx;
        try {
          await _player.seek(Duration.zero, index: _currentIndex);
          await _player.play();
          return;
        } catch (_) {}
      }

      if (idx != -1) {
        _currentIndex = idx;
      } else {
        _queue.add(song);
        _currentIndex = _queue.length - 1;
      }

      try {
        await _player.pause();
      } catch (_) {}
      if (currentToken != _sessionToken) return;

      final source = _createAudioSource(song);
      await _player.setAudioSource(source).timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw TimeoutException('Single song load timed out'),
      );
      if (currentToken != _sessionToken) return;

      await _player.play();
    } catch (e) {
      debugPrint('playSong error: $e');
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_currentSong != null) {
        await _player.play();
      } else if (_queue.isNotEmpty) {
        await playSong(_queue.first);
      }
    }
  }

  Future<void> play() async {
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
    _currentSong = null;
    _queue = [];
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> next({bool autoLoop = false}) async {
    if (_player.hasNext) {
      await _player.seekToNext();
      return;
    }

    if (_queue.isEmpty) return;

    if (_isShuffle && _shuffleIndices.isNotEmpty) {
      final currentPosInShuffle = _shuffleIndices.indexOf(_currentIndex);
      if (currentPosInShuffle >= 0 && currentPosInShuffle < _shuffleIndices.length - 1) {
        _currentIndex = _shuffleIndices[currentPosInShuffle + 1];
        if (_player.audioSource is ConcatenatingAudioSource) {
          await _player.seek(Duration.zero, index: _currentIndex);
          await _player.play();
        } else {
          await playSong(_queue[_currentIndex]);
        }
      } else if (_repeatMode == RepeatMode.all || autoLoop) {
        _currentIndex = _shuffleIndices.first;
        if (_player.audioSource is ConcatenatingAudioSource) {
          await _player.seek(Duration.zero, index: _currentIndex);
          await _player.play();
        } else {
          await playSong(_queue[_currentIndex]);
        }
      } else {
        await _handleEndOfQueue();
      }
      return;
    }

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      if (_player.audioSource is ConcatenatingAudioSource) {
        await _player.seek(Duration.zero, index: _currentIndex);
        await _player.play();
      } else {
        await playSong(_queue[_currentIndex]);
      }
    } else if (_repeatMode == RepeatMode.all || autoLoop) {
      // End of card/queue reached: wrap around to first song so music never stops!
      _currentIndex = 0;
      if (_player.audioSource is ConcatenatingAudioSource) {
        await _player.seek(Duration.zero, index: 0);
        await _player.play();
      } else {
        await playSong(_queue[0]);
      }
    } else {
      await _handleEndOfQueue();
    }
  }

  Future<void> previous() async {
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }

    if (_player.hasPrevious) {
      await _player.seekToPrevious();
      return;
    }

    if (_queue.isEmpty) return;

    if (_isShuffle && _shuffleIndices.isNotEmpty) {
      final currentPosInShuffle = _shuffleIndices.indexOf(_currentIndex);
      if (currentPosInShuffle > 0) {
        _currentIndex = _shuffleIndices[currentPosInShuffle - 1];
        if (_player.audioSource is ConcatenatingAudioSource) {
          await _player.seek(Duration.zero, index: _currentIndex);
          await _player.play();
        } else {
          await playSong(_queue[_currentIndex]);
        }
      } else {
        _currentIndex = _shuffleIndices.last;
        if (_player.audioSource is ConcatenatingAudioSource) {
          await _player.seek(Duration.zero, index: _currentIndex);
          await _player.play();
        } else {
          await playSong(_queue[_currentIndex]);
        }
      }
      return;
    }

    if (_currentIndex > 0) {
      _currentIndex--;
      if (_player.audioSource is ConcatenatingAudioSource) {
        await _player.seek(Duration.zero, index: _currentIndex);
        await _player.play();
      } else {
        await playSong(_queue[_currentIndex]);
      }
    } else {
      // Wrap to the last song
      _currentIndex = _queue.length - 1;
      if (_player.audioSource is ConcatenatingAudioSource) {
        await _player.seek(Duration.zero, index: _currentIndex);
        await _player.play();
      } else {
        await playSong(_queue[_currentIndex]);
      }
    }
  }

  Future<void> _handleEndOfQueue() async {
    try {
      await _player.pause();
      await _player.seek(Duration.zero);
    } catch (_) {}
  }

  void toggleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        _player.setLoopMode(LoopMode.all);
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        _player.setLoopMode(LoopMode.one);
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        _player.setLoopMode(LoopMode.off);
        break;
    }
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    _player.setShuffleModeEnabled(_isShuffle);
    if (_isShuffle) {
      _generateShuffleIndices();
    }
  }

  void _generateShuffleIndices() {
    _shuffleIndices = List.generate(_queue.length, (i) => i)..shuffle();
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  Future<void> setVolume(double vol) async {
    await _player.setVolume(vol.clamp(0.0, 1.0));
  }

  void dispose() {
    _player.dispose();
  }
}
