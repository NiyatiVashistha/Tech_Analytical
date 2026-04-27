import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class ResponsiveShell extends StatelessWidget {
  final Widget child;

  const ResponsiveShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          // Mobile Layout
          return Scaffold(
            backgroundColor: const Color(0xFFF5F7FA), // Soft background 
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              selectedItemColor: AppTheme.primaryBlue,
              unselectedItemColor: Colors.grey,
              currentIndex: _calculateSelectedIndex(context),
              onTap: (index) => _onItemTapped(index, context),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Analytics'),
                BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
                BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
              ],
            ),
          );
        } else {
          // Web / Tablet Layout
          return Scaffold(
            backgroundColor: const Color(0xFFF5F7FA),
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: Colors.white,
                  elevation: 5,
                  selectedIndex: _calculateSelectedIndex(context),
                  onDestinationSelected: (index) => _onItemTapped(index, context),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(color: AppTheme.primaryBlue),
                  selectedLabelTextStyle: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold),
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Analytics')),
                    NavigationRailDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: Text('Students')),
                    NavigationRailDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: Text('Events')),
                  ],
                ),
                Expanded(child: child),
              ],
            ),
          );
        }
      },
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    // Basic router tracking hook
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/hod/students')) return 1;
    if (location.startsWith('/hod/events')) return 2;
    return 0; // Default dashboard
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/hod/dashboard');
        break;
      case 1:
        context.go('/hod/students');
        break;
      case 2:
        context.go('/hod/events');
        break;
    }
  }
}
