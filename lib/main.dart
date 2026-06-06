import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/router/app_router.dart';
import 'core/config/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configure Crashlytics — record all Flutter + platform errors
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Initialize SharedPreferences before ProviderScope
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const LinguaFlowApp(),
    ),
  );
}

class LinguaFlowApp extends ConsumerStatefulWidget {
  const LinguaFlowApp({super.key});

  @override
  ConsumerState<LinguaFlowApp> createState() => _LinguaFlowAppState();
}

class _LinguaFlowAppState extends ConsumerState<LinguaFlowApp> {
  late final _router = AppRouter.createRouter(
    ref.read(firebaseAuthProvider),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LinguaFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
