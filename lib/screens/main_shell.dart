import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'create_hub_screen.dart';
import 'home_screen.dart';
import 'memories_screen.dart';
import 'profile_screen.dart';
import 'timeline_screen.dart';

/// Kerangka navigasi utama dengan 5 menu navigasi bawah:
/// Beranda, Kenangan, Buat, Linimasa, Profil.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigateTab: _switchTab),
      const MemoriesScreen(),
      const CreateHubScreen(),
      const TimelineScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        backgroundColor: Theme.of(context).cardColor,
        indicatorColor: AppColors.softLavender,
        elevation: 4,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.indigo),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon:
                Icon(Icons.photo_library_rounded, color: AppColors.indigo),
            label: 'Kenangan',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon:
                Icon(Icons.add_circle_rounded, color: AppColors.teal),
            label: 'Buat',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline_outlined),
            selectedIcon: Icon(Icons.timeline_rounded, color: AppColors.indigo),
            label: 'Linimasa',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.indigo),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
