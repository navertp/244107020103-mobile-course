import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'core/format.dart';
import 'features/ai_assistant/presentation/pages/ai_chat_page.dart';
import 'features/announcements/presentation/pages/announcement_page.dart';
import 'features/announcements/presentation/pages/home_page.dart';
import 'features/auth/presentation/pages/login_page.dart';

const kRouteHome = kDefaultRoute;
const kRouteLogin = '/login';
const kRouteAiChat = '/ai-chat';
const kRouteAnnouncementPrefix = '/pengumuman';
const kRouteAnnouncementPattern = '/pengumuman/:id';

String announcementRoute(String id) => '$kRouteAnnouncementPrefix/$id';

GoRouter createRouter({
  required bool Function() isLoggedIn,
  required Listenable refreshListenable,
}) {
  return GoRouter(
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final loggedIn = isLoggedIn();
      final goingLogin = state.matchedLocation == kRouteLogin;
      if (!loggedIn && !goingLogin) return kRouteLogin;
      if (loggedIn && goingLogin) return kRouteHome;
      return null;
    },
    routes: [
      GoRoute(path: kRouteLogin, builder: (_, _) => const LoginPage()),
      GoRoute(path: kRouteHome, builder: (_, _) => const HomePage()),
      GoRoute(path: kRouteAiChat, builder: (_, _) => const AiChatPage()),
      GoRoute(
        path: kRouteAnnouncementPattern,
        builder: (_, state) =>
            AnnouncementPage(id: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
}
