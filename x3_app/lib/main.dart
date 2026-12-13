import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/app_provider.dart';
import 'screens/app_shell.dart';
import 'services/firestore_service.dart';
import 'utils/constants.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    runApp(_SetupErrorApp(error: e.toString()));
    return;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(FirestoreService()),
      child: const X3App(),
    ),
  );
}

/// True on web and desktop.
/// Real Android and iOS devices use the full screen.
bool get _isDesktopLike =>
    kIsWeb ||
    const {
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    }.contains(defaultTargetPlatform);

/// Displays the application inside a smartphone frame
/// when running on a desktop or wide browser window.
///
/// The app always lays out on a fixed 390 x 844 screen (a typical phone).
/// If the browser window is smaller, the whole phone is scaled down
/// visually with a FittedBox instead of squeezing the app's layout.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.child,
  });

  final Widget child;

  static const double _screenWidth = 390;
  static const double _screenHeight = 844;
  static const double _bezel = 12;
  static const double _border = 3;
  static const double _safeTop = 38;
  static const double _safeBottom = 18;

  // Outer size of the phone = screen + bezel + border on both sides.
  static const double _phoneWidth = _screenWidth + (_bezel + _border) * 2;
  static const double _phoneHeight = _screenHeight + (_bezel + _border) * 2;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);

        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : media.size.width;

        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : media.size.height;

        final showFrame = _isDesktopLike && width >= 700 && height >= 500;

        // On real phones and narrow windows, use the full screen.
        if (!showFrame) {
          return child;
        }

        // Give the application the dimensions of the phone screen.
        final innerMedia = media.copyWith(
          size: const Size(_screenWidth, _screenHeight),
          padding: const EdgeInsets.only(
            top: _safeTop,
            bottom: _safeBottom,
          ),
          viewPadding: const EdgeInsets.only(
            top: _safeTop,
            bottom: _safeBottom,
          ),
          viewInsets: EdgeInsets.zero,
        );

        return ColoredBox(
          color: const Color(0xFF05070F),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  width: _phoneWidth,
                  height: _phoneHeight,
                  padding: const EdgeInsets.all(_bezel),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(
                      color: const Color(0xFF2B3150),
                      width: _border,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x3300D1FF),
                        blurRadius: 40,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: MediaQuery(
                      data: innerMedia,
                      child: Stack(
                        children: [
                          // Application content.
                          Positioned.fill(
                            child: child,
                          ),

                          // Smartphone notch.
                          Positioned(
                            top: 8,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 110,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Smartphone home indicator.
                          Positioned(
                            bottom: 6,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 120,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Main application.
class X3App extends StatelessWidget {
  const X3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) {
        return PhoneFrame(
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const AppShell(),
    );
  }
}

/// Displays an error when Firebase initialization fails.
class _SetupErrorApp extends StatelessWidget {
  const _SetupErrorApp({
    required this.error,
  });

  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cloud_off,
                  size: 48,
                  color: AppColors.live,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Firebase is not configured',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Run `flutterfire configure` in the project root, then restart the app. '
                  'See README.md → Firebase Setup.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}