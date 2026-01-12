import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'screens/splash/splash_screen.dart';
import 'utils/app_colors.dart';
import 'widgets/auth_wrapper.dart';
import 'screens/dashboard/main_tab.dart';
import 'package:provider/provider.dart';
import 'providers/dashboard_provider.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Don't initialize Firebase again in background handler
  // Firebase is already initialized in main()

  final data = message.data;
  final callerName = data['callerName'] ?? 'Caller';
  final channel = data['channel'] ?? 'unknown';
  final isVideo = (data['isVideo'] == 'true') || (data['isVideo'] == true);
  print(
    '📞 Incoming call notification: $callerName, Channel: $channel, Video: $isVideo',
  );
  // In a real implementation, this would trigger a system notification
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        // Add other providers here if needed
      ],
      child: MaterialApp(
        title: 'Dream Voice Chat',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.light(
            primary: AppColors.brandBlue,
            secondary: AppColors.brandPurple,
            surface: AppColors.surface,
          ),
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/dashboard': (context) => const MainTabScreen(),
          // Add other routes here
        },
      ),
    );
  }
}
