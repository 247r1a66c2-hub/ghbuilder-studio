import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/insights_screen.dart';
import 'screens/soundscapes_screen.dart';
import 'screens/tonight_screen.dart';
import 'services/sleep_storage_service.dart';
import 'services/soundscape_audio_service.dart';
import 'theme/sleep_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = SleepStorageService();
  await storageService.init();

  final audioService = SoundscapeAudioService();
  await audioService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SleepStorageService>.value(value: storageService),
        ChangeNotifierProvider<SoundscapeAudioService>.value(value: audioService),
      ],
      child: const NocturneApp(),
    ),
  );
}

class NocturneApp extends StatelessWidget {
  const NocturneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nocturne Sleep',
      debugShowCheckedModeBanner: false,
      theme: SleepTheme.darkTheme,
      home: const NocturneShell(),
    );
  }
}

class NocturneShell extends StatefulWidget {
  const NocturneShell({super.key});

  @override
  State<NocturneShell> createState() => _NocturneShellState();
}

class _NocturneShellState extends State<NocturneShell> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    TonightScreen(),
    SoundscapesScreen(),
    InsightsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        backgroundColor: SleepTheme.surfaceElevated,
        indicatorColor: SleepTheme.moonAmber.withOpacity(0.16),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.nightlight_outlined),
            selectedIcon: Icon(Icons.nightlight_round, color: SleepTheme.moonAmber),
            label: 'Tonight',
          ),
          NavigationDestination(
            icon: Icon(Icons.graphic_eq_outlined),
            selectedIcon: Icon(Icons.graphic_eq, color: SleepTheme.moonAmber),
            label: 'Soundscapes',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights, color: SleepTheme.moonAmber),
            label: 'Sleep Log',
          ),
        ],
      ),
    );
  }
}
