import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/main_navigation_controller.dart';
import '../controllers/theme_controller.dart';

import 'catalog_view.dart';
import 'html_list_view.dart';
import 'profile_view.dart';

class MainScreen extends StatelessWidget {
  MainScreen({super.key});

  final MainNavController navController = Get.put(MainNavController());
  final ThemeController themeController = Get.put(ThemeController());

  final List<Widget> pages = [
    HomeBooksView(), // Home
    CatalogView(),   // Library
    ProfileView(),   // Profile
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bool isDark = themeController.isDarkMode.value;
      final ThemeData theme = isDark ? ThemeData.dark() : ThemeData.light();

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,

        // ================= BODY =================
        body: IndexedStack(
          index: navController.currentIndex.value,
          children: pages,
        ),

        // ================= BOTTOM NAVIGATION =================
        bottomNavigationBar: _minimalBottomBar(isDark),
      );
    });
  }

  // Bottom navigation bar
  Widget _minimalBottomBar(bool isDark) {
    final Color background = isDark ? Colors.grey[900]! : Colors.white;
    final Color divider = isDark ? Colors.white24 : Colors.black12;

    return Container(
      height: 77,
      decoration: BoxDecoration(
        color: background,
        border: Border(
          top: BorderSide(color: divider, width: 1),
        ),
      ),
      child: Row(
        children: [
          _iconItem(index: 0, icon: Icons.home, isDark: isDark),
          _iconItem(index: 1, icon: Icons.view_list_outlined, isDark: isDark),
          _iconItem(index: 2, icon: Icons.person, isDark: isDark),
        ],
      ),
    );
  }

  Widget _iconItem({
    required int index,
    required IconData icon,
    required bool isDark,
  }) {
    return Expanded(
      child: Obx(() {
        final isActive = navController.currentIndex.value == index;
        final Color activeColor = isDark ? Colors.white70 : Colors.black54;
        final Color inactiveColor = isDark ? Colors.white38 : Colors.black;

        return InkWell(
          onTap: () => navController.changeTab(index),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Center(
            child: Icon(
              icon,
              size: 26,
              color: isActive ? activeColor : inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}
