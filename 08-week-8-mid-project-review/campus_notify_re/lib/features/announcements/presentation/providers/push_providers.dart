import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers.dart';
import '../../data/firebase_push_gateway.dart';
import '../../data/repositories/device_repository_impl.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/repositories/push_gateway.dart';
import '../../domain/usecases/setup_push.dart';

final pushGatewayProvider = Provider<PushGateway>((ref) {
  return const FirebasePushGateway();
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(tokenStoreProvider),
  );
});

final setupPushProvider = Provider<SetupPush>((ref) {
  return SetupPush(
    ref.watch(pushGatewayProvider),
    ref.watch(deviceRepositoryProvider),
  );
});

final pushTokenProvider = AsyncNotifierProvider<PushTokenNotifier, String?>(
  PushTokenNotifier.new,
);

final pendingDeepLinkProvider =
    NotifierProvider<PendingDeepLinkNotifier, String?>(
      PendingDeepLinkNotifier.new,
    );

class PushTokenNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<void> setup() async {
    state = const AsyncLoading();
    final result = await ref
        .read(setupPushProvider)
        .call(onTokenChanged: (token) => state = AsyncData(token));
    state = AsyncData(result.token);
  }
}

class PendingDeepLinkNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setRoute(String route) => state = route;

  String? take() {
    final route = state;
    state = null;
    return route;
  }
}
