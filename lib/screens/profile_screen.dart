import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/cloud_backend_service.dart';
import '../services/data_saver_service.dart';
import '../services/language_service.dart';
import '../services/update_service.dart';
import '../services/app_share_service.dart';
import '../theme/app_colors.dart';
import '../widgets/mini_player.dart';
import 'equalizer_screen.dart';

/// ==========================================
/// SCREEN 3: MY PROFILE SCREEN
/// Matching UI Reference (Mockup Screen 3)
/// ==========================================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final backend = Provider.of<CloudBackendService>(context);
        final lang = LanguageService();
        final user = backend.currentUser;

        return Scaffold(
          backgroundColor: const Color(0xFF070B14),
          bottomNavigationBar: const MiniPlayer(),
          appBar: AppBar(
            backgroundColor: const Color(0xFF070B14),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'My Profile',
              style: GoogleFonts.syne(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                onPressed: () => _showSettingsSheet(context, lang),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              children: [
                // 1. Profile Header Card (Avatar with Glowing Neon Ring + Edit Pencil)
                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer Neon Glow Ring
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const SweepGradient(
                                colors: [
                                  Color(0xFF00E5FF),
                                  Color(0xFF7C4DFF),
                                  Color(0xFFFF007A),
                                  Color(0xFF00E5FF),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C4DFF).withOpacity(0.5),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          // Inner Dark Container
                          Container(
                            width: 86,
                            height: 86,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF070B14),
                            ),
                            child: Center(
                              child: Text(
                                (user?.fullName.isNotEmpty == true)
                                    ? user!.fullName.substring(0, 1).toUpperCase()
                                    : 'M',
                                style: GoogleFonts.syne(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  foreground: Paint()
                                    ..shader = const LinearGradient(
                                      colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
                                    ).createShader(const Rect.fromLTWH(0, 0, 40, 40)),
                                ),
                              ),
                            ),
                          ),
                          // Pencil Edit Badge at bottom right
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E5FF),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF070B14), width: 2),
                              ),
                              child: const Icon(Icons.edit_rounded, color: Colors.black, size: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // User Name
                      Text(
                        (user?.fullName.isNotEmpty == true) ? user!.fullName : 'MSIXA User',
                        style: GoogleFonts.syne(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      // Subtitle
                      Text(
                        'Music & Entertainment',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Purple Free Account Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF).withOpacity(0.25),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF7C4DFF).withOpacity(0.6), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.workspace_premium_rounded, color: Color(0xFF00E5FF), size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Free Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Menu Item: My Account
                _buildMenuItem(
                  icon: Icons.person_outline_rounded,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'My Account',
                  subtitle: 'Manage your profile and preferences',
                  onTap: () => _showAccountInfoDialog(context, user),
                ),
                const SizedBox(height: 10),

                // 3. Highlighted VIP Menu Item: Sound FX & Equalizer (Screen 3 Highlight)
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.6), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E5FF).withOpacity(0.15),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EqualizerScreen()),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                                ),
                              ),
                              child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Sound FX & Equalizer',
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00E5FF).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'VIP',
                                          style: TextStyle(
                                            color: Color(0xFF00E5FF),
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Bass boost, presets and audio effects',
                                    style: TextStyle(color: Colors.white60, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF00E5FF), size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 4. Menu Item: My Favourites
                _buildMenuItem(
                  icon: Icons.favorite_outline_rounded,
                  iconColor: const Color(0xFFFF007A),
                  title: 'My Favourites',
                  subtitle: 'Liked music, videos and shows',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Favourites synced with your local library!')),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 5. Menu Item: My Watchlist
                _buildMenuItem(
                  icon: Icons.bookmark_outline_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  title: 'My Watchlist',
                  subtitle: 'Saved movies, series and dramas',
                  onTap: () {
                    Navigator.pop(context); // Go back to Entertainment tab
                  },
                ),
                const SizedBox(height: 10),

                // 6. Menu Item: Watch History
                _buildMenuItem(
                  icon: Icons.history_rounded,
                  iconColor: const Color(0xFF3B82F6),
                  title: 'Watch History',
                  subtitle: 'Recently watched content',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 10),

                // 7. Menu Item: Downloads
                _buildMenuItem(
                  icon: Icons.download_rounded,
                  iconColor: const Color(0xFF06B6D4),
                  title: 'Downloads',
                  subtitle: 'Offline videos and audio',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Local device music scanner available in Library')),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 8. Menu Item: App Settings
                _buildMenuItem(
                  icon: Icons.settings_outlined,
                  iconColor: const Color(0xFF94A3B8),
                  title: 'App Settings',
                  subtitle: 'Playback, theme and data usage',
                  onTap: () => _showSettingsSheet(context, lang),
                ),
                const SizedBox(height: 10),

                // 9. Menu Item: Share MSIXA
                _buildMenuItem(
                  icon: Icons.share_outlined,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'Share MSIXA',
                  subtitle: 'Invite friends to use the app',
                  onTap: () => AppShareService.shareAppApk(),
                ),
                const SizedBox(height: 10),

                // 10. Menu Item: About MSIXA
                _buildMenuItem(
                  icon: Icons.info_outline_rounded,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'About MSIXA',
                  subtitle: 'App version, terms and support',
                  onTap: () => _showAboutDialog(context),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101726),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAccountInfoDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Account Details',
          style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogRow('Name', user?.fullName ?? 'MSIXA User'),
            _dialogRow('User ID', user?.phoneNumber ?? 'Free Account'),
            _dialogRow('Email', user?.email ?? 'msixa.user@gmail.com'),
            _dialogRow('Status', 'Active / VIP Ready'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Color(0xFF00E5FF))),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, LanguageService lang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF101726),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App Settings',
              style: GoogleFonts.syne(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: DataSaverService(),
              builder: (context, _) {
                final saver = DataSaverService();
                return SwitchListTile(
                  secondary: Icon(
                    saver.isEnabled ? Icons.data_saver_on_rounded : Icons.high_quality_rounded,
                    color: saver.isEnabled ? const Color(0xFF10B981) : const Color(0xFF00E5FF),
                  ),
                  title: Text(
                    lang.isHindi ? 'डेटा सेवर मोड (Data Saver)' : 'Data Saver Mode',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    saver.isEnabled
                        ? (lang.isHindi ? 'चालू: 96kbps ऑडियो / 480p वीडियो (कम डेटा खर्च)' : 'ON: 96kbps audio & 480p video (~70% less data)')
                        : (lang.isHindi ? 'बंद: HD स्ट्रीमिंग (अधिक डेटा खर्च)' : 'OFF: HD audio & video streaming'),
                    style: const TextStyle(color: Colors.white60, fontSize: 11.5),
                  ),
                  value: saver.isEnabled,
                  activeColor: const Color(0xFF10B981),
                  onChanged: (v) => saver.setEnabled(v),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.language_rounded, color: Color(0xFF00E5FF)),
              title: const Text('Language (भाषा)', style: TextStyle(color: Colors.white)),
              trailing: TextButton(
                onPressed: () {
                  lang.toggleLanguage();
                  Navigator.pop(ctx);
                },
                child: Text(
                  lang.displayLabel,
                  style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.system_update_rounded, color: Color(0xFF00E5FF)),
              title: const Text('Check for Updates', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                UpdateService.checkForUpdate(context, autoPrompt: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text('About MSIXA', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('MSIXA Player - Music, Movies & Entertainment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            SizedBox(height: 6),
            Text('Version: 1.0.155 (Release)', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12)),
            SizedBox(height: 6),
            Text('All entertainment streams, movies, and shows are licensed or free public domain broadcasts.', style: TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              UpdateService.checkForUpdate(context, autoPrompt: false);
            },
            child: const Text('Check Update', style: TextStyle(color: Color(0xFF00E5FF))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
