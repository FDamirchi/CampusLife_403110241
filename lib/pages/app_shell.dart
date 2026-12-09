import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import 'home_page.dart';
import 'schedule_page.dart';
import 'courses_page.dart';
import 'calendar_page.dart';
import 'profile_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({required this.store, super.key});
  final AppStore store;
  @override State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;
  List<NavigationDestination> get destinations => [
    NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: tr('خانه', "Home")),
    NavigationDestination(icon: const Icon(Icons.view_week_outlined), selectedIcon: const Icon(Icons.view_week), label: tr('برنامه', "Schedule")),
    NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: tr('کلاس‌ها', "Courses")),
    NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month), label: tr('تقویم', "Calendar")),
    NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: tr('پروفایل', "Profile")),
  ];
  void switchTo(int index) => setState(() => selected = index);

  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, child) {
      final screens = [
        HomePage(store: widget.store, goToTab: switchTo),
        SchedulePage(store: widget.store),
        CoursesPage(store: widget.store),
        CalendarPage(store: widget.store),
        ProfilePage(store: widget.store),
      ];
      return LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final body = IndexedStack(index: selected, children: screens);
        if (wide) {
          return Scaffold(body: SafeArea(child: Row(children: [
            NavigationRail(selectedIndex: selected, onDestinationSelected: switchTo,
              labelType: NavigationRailLabelType.all, backgroundColor: Theme.of(context).colorScheme.surface,
              selectedIconTheme: const IconThemeData(color: AppColors.indigo),
              destinations: destinations.map((d) => NavigationRailDestination(icon: d.icon, selectedIcon: d.selectedIcon, label: Text(d.label))).toList()),
            const VerticalDivider(width: 1), Expanded(child: body),
          ])));
        }
        return Scaffold(body: body, bottomNavigationBar: NavigationBar(
          selectedIndex: selected, onDestinationSelected: switchTo,
          backgroundColor: Theme.of(context).colorScheme.surface, indicatorColor: AppColors.indigo.withValues(alpha: 0.12),
          destinations: destinations,
        ));
      });
    },
  );
}
