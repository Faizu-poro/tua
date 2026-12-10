import 'package:material_ui/material_ui.dart';
import 'package:flutter_gemma/flutter_gemma.dart' show FlutterGemma;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/buddy_screen.dart';
import 'screens/cycle_screen.dart';
import 'screens/garden_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/onboarding_screen.dart';
import 'state/tua_state.dart';
import 'theme/tua_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterGemma.initialize(maxDownloadRetries: 10);
  runApp(const ProviderScope(child: TuaApp()));
}

class TuaApp extends ConsumerWidget {
  const TuaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tuaStateProvider);
    return MaterialApp(
      title: state.discreetMode ? 'Notes' : 'Tua',
      debugShowCheckedModeBanner: false,
      theme: TuaTheme.light(state.vibe),
      darkTheme: TuaTheme.dark(state.vibe),
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const _TuaSplashGate(),
    );
  }
}

class _TuaSplashGate extends StatelessWidget {
  const _TuaSplashGate();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // The tulip "t" logo, cropped in to fill a rounded square.
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(44),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(44),
                    child: Transform.scale(
                      scale: 1.55,
                      child: Image.asset(
                        'assets/icon/tua_icon.jpg',
                        width: 190,
                        height: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          color: TuaColors.blush,
                          alignment: Alignment.center,
                          child: Text(
                            'tua',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'say it softly.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'your thoughts, only yours.',
                  style: TextStyle(color: TuaColors.muted),
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => OnboardingScreen(
                          onFinished: (BuildContext navContext) {
                            Navigator.of(navContext).pushAndRemoveUntil(
                              MaterialPageRoute<void>(
                                builder: (_) => const _TuaHomeShell(),
                              ),
                              (_) => false,
                            );
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('Begin'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TuaHomeShell extends ConsumerStatefulWidget {
  const _TuaHomeShell();

  @override
  ConsumerState<_TuaHomeShell> createState() => _TuaHomeShellState();
}

class _TuaHomeShellState extends ConsumerState<_TuaHomeShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final cycleEnabled = ref.watch(tuaStateProvider.select((s) => s.cycleEnabled));
    final screens = <Widget>[
      HomeScreen(onGoToTab: _goToTab),
      const BuddyScreen(),
      GardenScreen(onGoToLibrary: () => _goToTab(cycleEnabled ? 4 : 3)),
      if (cycleEnabled) const CycleScreen(),
      const LibraryScreen(),
    ];

    final safeIndex = _selectedIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: safeIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: _goToTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Buddy',
          ),
          const NavigationDestination(
            icon: Icon(Icons.park_outlined),
            selectedIcon: Icon(Icons.park),
            label: 'Garden',
          ),
          if (cycleEnabled)
            const NavigationDestination(
              icon: Icon(Icons.local_florist_outlined),
              selectedIcon: Icon(Icons.local_florist),
              label: 'Cycle',
            ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}
