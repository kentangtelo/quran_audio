import 'package:flutter/material.dart';

import 'package:quran_music/src/core/theme/app_colors.dart';

/// Bottom navigation bar with three tabs: Home, Search, and Surahs.
///
/// Uses a fixed [BottomNavigationBarType] with [AppColors.emerald] as the
/// selected item color. Built as a [StatelessWidget] to keep it lightweight.
class AppBottomNav extends StatelessWidget {
  /// The index of the currently selected tab.
  final int currentIndex;

  /// Called when the user taps a navigation item, providing the tapped [index].
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.emerald,
      unselectedItemColor: Colors.black45,
      backgroundColor: Colors.white,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        BottomNavigationBarItem(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Surahs',
        ),
      ],
    );
  }
}
