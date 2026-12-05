import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized mobile data & bandwidth controller for Msixa Player.
///
/// Defaults to Data Saver ON so audio streams at crisp 96 kbps AAC (~4 MB/song
/// instead of 7-13+ MB/song), video streams cap at 480p instead of 1080p, and
/// thumbnails load compact 150x150 artwork instead of 500x500 (~88% less data).
class DataSaverService extends ChangeNotifier {
  static final DataSaverService _instance = DataSaverService._internal();
  factory DataSaverService() => _instance;
  DataSaverService._internal();

  static const String _prefKeyEnabled = 'msixa_data_saver_enabled_v1';

  bool _isEnabled = true;
  bool _initialized = false;

  bool get isEnabled => _isEnabled;

  /// Target audio stream bitrate label for UI & telemetry.
  String get audioQualityLabel =>
      _isEnabled ? 'Data Saver • 96 kbps AAC' : 'HD Studio • 160 kbps AAC';

  /// Target video resolution cap for Shorts / OTT playback.
  int get maxVideoHeight => _isEnabled ? 480 : 720;

  /// Loads persisted user preference (defaults to Data Saver ON).
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_prefKeyEnabled)) {
        _isEnabled = prefs.getBool(_prefKeyEnabled) ?? true;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Toggles Data Saver mode and persists selection.
  Future<void> setEnabled(bool value) async {
    if (_isEnabled == value) return;
    _isEnabled = value;
    _initialized = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKeyEnabled, value);
    } catch (_) {}
  }

  Future<void> toggle() => setEnabled(!_isEnabled);

  /// Rewrites a JioSaavn CDN audio URL according to Data Saver preference.
  /// `_96.mp4` uses ~40% less data than `_160.mp4` and ~68% less than `_320.mp4`.
  String optimizeSaavnAudioUrl(String url) {
    if (url.isEmpty) return url;
    if (_isEnabled) {
      return url
          .replaceAll('_320.mp4', '_96.mp4')
          .replaceAll('_160.mp4', '_96.mp4');
    }
    return url
        .replaceAll('_320.mp4', '_160.mp4')
        .replaceAll('_96.mp4', '_160.mp4');
  }

  /// Selects compact 150x150 artwork in Data Saver (~9 KB vs ~81 KB for 500x500).
  String optimizeSaavnArtworkUrl(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final trimmed = url.trim();
    final targetSize = _isEnabled ? '150x150' : '500x500';
    return trimmed
        .replaceAll('50x50', targetSize)
        .replaceAll('150x150', targetSize)
        .replaceAll('500x500', targetSize);
  }
}
