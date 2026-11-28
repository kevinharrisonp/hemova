import 'package:flutter/material.dart';

import '../theme.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_donors_screen.dart';
import 'screens/admin_users_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _pages = [
    AdminDashboardScreen(),
    AdminDonorsScreen(),
    AdminUsersScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, -1))
          ]),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: Colors.white,
              indicatorColor: HC.primary.withOpacity(0.1),
              height: 64,
              labelTextStyle: WidgetStateProperty.resolveWith((st) =>
                  HText.labelSm.copyWith(
                      color: st.contains(WidgetState.selected)
                          ? HC.primary
                          : HC.onSurfaceVariant,
                      fontWeight: st.contains(WidgetState.selected)
                          ? FontWeight.w600
                          : FontWeight.w500)),
              iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
                  color: st.contains(WidgetState.selected)
                      ? HC.primary
                      : HC.onSurfaceVariant)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: 'Dashboard'),
                NavigationDestination(
                    icon: Icon(Icons.water_drop_outlined),
                    selectedIcon: Icon(Icons.water_drop),
                    label: 'Donors'),
                NavigationDestination(
                    icon: Icon(Icons.people_outlined),
                    selectedIcon: Icon(Icons.people),
                    label: 'Users'),
              ],
            ),
          ),
        ),
      );
}
