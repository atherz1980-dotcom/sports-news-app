import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../view_models/matches_controller.dart';
import '../../view_models/news_controller.dart';
import '../../view_models/settings_controller.dart';
import '../bookmarks/views/bookmarks_view.dart';
import '../discover/views/discover_view.dart';
import '../home/views/home_view.dart';
import '../matches/views/matches_view.dart';
import '../settings/views/settings_view.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.newsController,
    required this.matchesController,
    required this.settingsController,
  });

  final NewsController newsController;
  final MatchesController matchesController;
  final SettingsController settingsController;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final pages = [
      HomeView(
        newsController: widget.newsController,
        settingsController: widget.settingsController,
      ),
      MatchesView(matchesController: widget.matchesController),
      DiscoverView(
        newsController: widget.newsController,
        settingsController: widget.settingsController,
      ),
      BookmarksView(newsController: widget.newsController),
      SettingsView(
        newsController: widget.newsController,
        settingsController: widget.settingsController,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.subtleBorder, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.sports_soccer_outlined),
              selectedIcon: Icon(Icons.sports_soccer_rounded),
              label: 'المباريات',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'المصادر',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded),
              label: 'المحفوظات',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
