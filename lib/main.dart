import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'theme/app_theme.dart';
import 'providers/player_provider.dart';
import 'services/cloud_backend_service.dart';
import 'services/data_saver_service.dart';
import 'services/language_service.dart';
import 'services/r2_storage_service.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/auth/auth_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize background audio playback with system notification controls
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.msixa.player.channel.audio',
      androidNotificationChannelName: 'Msixa Music Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    );
  } catch (_) {}

  // Fast Parallel Cloud & Service Initializations for Instant App Launch (<300ms)
  await Future.wait([
    LanguageService().init(),
    DataSaverService().init(),
    CloudBackendService().init(),
    R2StorageService().init(),
  ]);

  // Set system UI to immersive dark styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF131C2E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MsixaPlayerApp());
}

class MsixaPlayerApp extends StatelessWidget {
  const MsixaPlayerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PlayerProvider>(
          create: (_) => PlayerProvider(),
        ),
        ChangeNotifierProvider<CloudBackendService>.value(
          value: CloudBackendService(),
        ),
        ChangeNotifierProvider<R2StorageService>.value(
          value: R2StorageService(),
        ),
        ChangeNotifierProvider<LanguageService>.value(
          value: LanguageService(),
        ),
        ChangeNotifierProvider<DataSaverService>.value(
          value: DataSaverService(),
        ),
      ],
      child: AnimatedBuilder(
        animation: LanguageService(),
        builder: (context, _) {
          return MaterialApp(
            title: 'Msixa Player',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const UserAppRootView(),
          );
        },
      ),
    );
  }
}

class UserAppRootView extends StatefulWidget {
  const UserAppRootView({Key? key}) : super(key: key);

  @override
  State<UserAppRootView> createState() => _UserAppRootViewState();
}

class _UserAppRootViewState extends State<UserAppRootView> {
  @override
  Widget build(BuildContext context) {
    final backend = context.watch<CloudBackendService>();

    // Mandatory Verification Check: User must be registered with verified Phone OTP & Email
    if (!backend.isAuthenticated) {
      return AuthScreen(
        onAuthenticated: () {
          context.read<PlayerProvider>().onUserAuthenticated();
          setState(() {});
        },
      );
    }

    return const MainNavigationScreen();
  }
}
