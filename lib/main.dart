import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'providers/auth_provider.dart';
import 'providers/home_provider.dart';
import 'providers/recordings_provider.dart';
import 'providers/trips_provider.dart';
import 'providers/alerts_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/live_state_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0D0F0D),
  ));
  runApp(const PupCamApp());
}

class PupCamApp extends StatelessWidget {
  const PupCamApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => RecordingsProvider()),
        ChangeNotifierProvider(create: (_) => TripsProvider()),
        ChangeNotifierProvider(create: (_) => AlertsProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => LiveStateProvider()),
      ],
      child: MaterialApp(
        title: 'PupCam',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const AppRoot(),
      ),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AuthProvider>().initialize());
  }

  @override
  Widget build(BuildContext context) {
    return context.watch<AuthProvider>().isLoggedIn
        ? const MainShell()
        : const LoginScreen();
  }
}
