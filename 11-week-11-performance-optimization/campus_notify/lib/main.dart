import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/announcements/data/push_handlers.dart';
import 'features/announcements/presentation/providers/push_providers.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'routes.dart';
import 'shared/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Batasi ukuran cache gambar di memori (30 MB, maks 100 entri).
  PaintingBinding.instance.imageCache.maximumSize = 100;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 30 << 20;

  if (kProfileMode) {
    SchedulerBinding.instance.addTimingsCallback((timings) {
      for (final t in timings) {
        final uiMs = t.buildDuration.inMicroseconds / 1000.0;
        final rasterMs = t.rasterDuration.inMicroseconds / 1000.0;
        final totalMs = t.totalSpan.inMicroseconds / 1000.0;
        debugPrint(
          '[PERF] ui=${uiMs.toStringAsFixed(2)}ms '
          'raster=${rasterMs.toStringAsFixed(2)}ms '
          'total=${totalMs.toStringAsFixed(2)}ms',
        );
      }
    });
  }
  await Firebase.initializeApp();
  registerBackgroundHandler();

  final container = ProviderContainer(
    overrides: [
      tokenRefresherProvider.overrideWith(
        (ref) => ref.watch(authRepositoryProvider).refresh,
      ),
    ],
  );

  await initLocalNotifications(
    onNotificationTap: (route) =>
        container.read(pendingDeepLinkProvider.notifier).setRoute(route),
  );

  final authRefresh = ValueNotifier<int>(0);
  container.listen(authStateProvider, (_, _) => authRefresh.value++);

  final router = createRouter(
    isLoggedIn: () => container.read(authStateProvider).value ?? false,
    refreshListenable: authRefresh,
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: MyApp(router: router),
    ),
  );

  await container.read(authStateProvider.future);

  container.listen(pendingDeepLinkProvider, (_, route) {
    if (route == null) return;
    container.read(pendingDeepLinkProvider.notifier).take();
    router.push(route);
  });
  final pendingRoute = container.read(pendingDeepLinkProvider.notifier).take();
  if (pendingRoute != null) router.push(pendingRoute);

  listenForeground((route) => router.push(route));
  await handleTerminated((route) => router.push(route));
}

class MyApp extends StatelessWidget {
  const MyApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Campus Notify - Perf',
    showPerformanceOverlay: const bool.fromEnvironment('PERF_OVERLAY'),
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    routerConfig: router,
  );
}
