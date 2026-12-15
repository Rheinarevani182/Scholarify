// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'catalog_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: index, children: const [
          CatalogScreen(scholarships: false),
          CatalogScreen(scholarships: true),
          SavedScreen(),
          ProfileScreen()
        ]),
        bottomNavigationBar: Container(
            decoration: const BoxDecoration(boxShadow: [
              BoxShadow(
                  color: Color(0x0D213D73),
                  blurRadius: 17,
                  offset: Offset(0, -3))
            ]),
            child: NavigationBar(
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFE7F0FF),
              height: 75,
              selectedIndex: index,
              onDestinationSelected: (n) => setState(() {
                index = n;
              }),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore),
                    label: 'Jelajahi'),
                NavigationDestination(
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school),
                    label: 'Beasiswa'),
                NavigationDestination(
                    icon: Icon(Icons.bookmark_border),
                    selectedIcon: Icon(Icons.bookmark),
                    label: 'Tersimpan'),
                NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Akun'),
              ],
            )),
      );
}
