import 'package:flutter/material.dart';

import '../theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
            index: _index, children: const [HomeScreen(), ProfileScreen()]),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, -1))
          ]),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: Colors.white,
              indicatorColor: Colors.transparent,
              height: 64,
              labelTextStyle: WidgetStateProperty.resolveWith((st) => HText.labelSm.copyWith(
                  color: st.contains(WidgetState.selected) ? HC.primary : HC.onSurfaceVariant,
                  fontWeight: st.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500)),
              iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
                  color: st.contains(WidgetState.selected) ? HC.primary : HC.onSurfaceVariant)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(
                    icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
              ],
            ),
          ),
        ),
      );
}
