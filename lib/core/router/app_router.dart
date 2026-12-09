import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/chat/friends_hub_screen.dart';
import '../../features/community/community_screen.dart';
import '../../features/companion/companion_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/lists/my_lists_screen.dart';
import '../../features/manhwa/manhwa_details_screen.dart';
import '../../features/offline/offline_hub_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reader/smart_reader_screen.dart';
import '../../features/search/search_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (context, state) => const FriendsHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/work/:id',
        builder: (context, state) =>
            ManhwaDetailsScreen(workId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/reader/:workId/:chapterId',
        builder: (context, state) => SmartReaderScreen(
          workId: state.pathParameters['workId']!,
          chapterId: state.pathParameters['chapterId']!,
        ),
      ),
      GoRoute(
        path: '/lists',
        builder: (context, state) => const MyListsScreen(),
      ),
      GoRoute(
        path: '/offline',
        builder: (context, state) => const OfflineHubScreen(),
      ),
      GoRoute(
        path: '/companion',
        builder: (context, state) => const CompanionScreen(),
      ),
      GoRoute(
        path: '/companion/arcade',
        builder: (context, state) => const CompanionScreen(),
      ),
    ],
  );
}

class _MainNavShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _MainNavShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) => navigationShell.goBranch(
          idx,
          initialLocation: idx == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'البحث'),
          NavigationDestination(icon: Icon(Icons.forum_rounded), label: 'المجتمع'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_rounded), label: 'الدردشة'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'حسابي'),
        ],
      ),
    );
  }
}
