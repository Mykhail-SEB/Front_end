// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import 'map_tab.dart';
import 'history_tab.dart';
import 'settings_tab.dart';
import 'profile_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // PageController drives the PageView imperatively so swiping is disabled
  // (tabs are only reachable via the bottom bar) and jumps are instant.
  late final PageController _pageController =
      PageController(initialPage: _currentIndex);

  // One key per tab — PageStorage uses these to preserve each tab's scroll
  // position independently across switches.
  static const _keys = [
    PageStorageKey('tab_map'),
    PageStorageKey('tab_history'),
    PageStorageKey('tab_settings'),
    PageStorageKey('tab_profile'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    // jumpToPage avoids the sliding animation between distant tabs,
    // which looks wrong for a bottom-nav pattern.
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        // Disable finger-swipe — navigation is bottom-bar only.
        physics: const NeverScrollableScrollPhysics(),
        // Each child is built only when first visited, then kept alive by
        // PageView's internal KeepAlive wrappers — so MapTab's initState
        // does NOT re-run on a theme change.
        children: [
          MapTab(    key: _keys[0]),
          HistoryTab(key: _keys[1]),
          SettingsTab(key: _keys[2]),
          ProfileTab( key: _keys[3]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined),      label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.history),           label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline),    label: 'Profile'),
        ],
      ),
    );
  }
}