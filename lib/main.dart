// imports
import 'package:bait2073_assignment/a/models/auth_state.dart';
import 'package:bait2073_assignment/a/pages/login_page.dart';
import 'package:bait2073_assignment/a/pages/register_page.dart';
import 'package:bait2073_assignment/a/pages/settings_page.dart';
import 'package:bait2073_assignment/c/app_state.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// modules
import 'package:bait2073_assignment/community_app.dart';
import 'package:bait2073_assignment/event_app.dart';
import 'package:bait2073_assignment/c/ratings_and_feedback.dart';
import 'e/support_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      AppState.firebaseReady = true;
      debugPrint("✅ Firebase initialized in main()");

      final connectedRef = FirebaseDatabase.instance.ref(".info/connected");
      connectedRef.onValue.listen((event) {
        final connected = event.snapshot.value as bool? ?? false;
        if (connected) {
          debugPrint("✅ Connected to Firebase Realtime Database.");
        } else {
          debugPrint("❌ Not connected to Firebase Realtime Database.");
        }
      });
    } catch (e) {
      AppState.firebaseReady = false;
      debugPrint("⚠️ Firebase init failed, using local fallback: $e");
    }
  } else {
    AppState.firebaseReady = false;
    debugPrint("ℹ️ Firebase not configured; running with local storage fallback.");
  }

  await AppState.loadServicesFromFirebase();
  await AppState.loadFeedbacksFromFirebase();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: const CareCircleLauncherApp(),
    ),
  );
}

class CareCircleLauncherApp extends StatefulWidget {
  const CareCircleLauncherApp({super.key});

  @override
  State<CareCircleLauncherApp> createState() => _CareCircleLauncherAppState();
}

class _CareCircleLauncherAppState extends State<CareCircleLauncherApp> {
  bool _phonePreview = kIsWeb;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareCircle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            final showFrame = _phonePreview && constraints.maxWidth > 540;
            if (!showFrame) {
              return Stack(
                children: [
                  child,
                  if (constraints.maxWidth > 540)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Material(
                        color: Colors.transparent,
                        child: ActionChip(
                          avatar: const Icon(Icons.smartphone, size: 16),
                          label: const Text('Phone View'),
                          onPressed: () => setState(() => _phonePreview = true),
                        ),
                      ),
                    ),
                ],
              );
            }
            return Container(
              color: const Color(0xFF1E2433),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.phone_android, color: Colors.white70, size: 16),
                      const SizedBox(width: 6),
                      const Text(
                        'CareCircle • Virtual Mobile Preview',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        icon: const Icon(Icons.fullscreen, size: 16),
                        label: const Text('Full Web'),
                        onPressed: () => setState(() => _phonePreview = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: Container(
                      width: 412,
                      height: 820,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white24, width: 6),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 24,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: child,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      home: const _RootGate(),
      routes: {
        '/login':     (c) => const LoginPage(),
        '/register':  (c) => const RegisterPage(),
        '/settings':  (c) => const SettingsPage(),
        '/community': (c) => const CareCircleCommunityApp(embedded: true),
        '/events':    (c) => const CareCircleEventApp(embedded: true),
        '/support':   (c) => const CareCircleSupportApp(embedded: true),
        '/feedback':  (c) => const RatingsAndFeedback(embedded: true),
      },
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (auth.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.signedIn) {
      return const LoginPage();
    }
    return const _ModuleSelectorPage();
  }
}

class _ModuleSelectorPage extends StatelessWidget {
  const _ModuleSelectorPage();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CareCircle'),
        actions: [
          if (auth.isDemoMode)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Chip(
                label: Text('Demo', style: TextStyle(fontSize: 12)),
                visualDensity: VisualDensity.compact,
              ),
            ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthState>().logout(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade200, Colors.indigo.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ModuleCard(
                  icon: Icons.people,
                  label: 'Community',
                  onTap: () => Navigator.pushNamed(context, '/community'),
                ),
                const SizedBox(height: 24),
                _ModuleCard(
                  icon: Icons.event,
                  label: 'Events',
                  onTap: () => Navigator.pushNamed(context, '/events'),
                ),
                const SizedBox(height: 24),
                _ModuleCard(
                  icon: Icons.support_agent,
                  label: 'Support Services',
                  onTap: () => Navigator.pushNamed(context, '/support'),
                ),
                const SizedBox(height: 24),
                _ModuleCard(
                  icon: Icons.star_rate,
                  label: 'Ratings & Feedback',
                  onTap: () => Navigator.pushNamed(context, '/feedback'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ModuleCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 32),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
