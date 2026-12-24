import '../../../../core/failures.dart';
import '../repositories/device_repository.dart';
import '../repositories/push_gateway.dart';

class SetupPush {
  const SetupPush(this._gateway, this._devices);

  final PushGateway _gateway;
  final DeviceRepository _devices;

  Future<({String? token, Failure? failure})> call({
    void Function(String token)? onTokenChanged,
  }) async {
    final granted = await _gateway.requestPermission();
    if (!granted) {
      return (
        token: null,
        failure: const LocalFailure('Izin notifikasi ditolak.'),
      );
    }

    final token = await _gateway.getToken();
    Failure? failure;
    if (token != null) {
      onTokenChanged?.call(token);
      failure = await _register(token);
    }

    _gateway.onTokenRefresh.listen((newToken) async {
      onTokenChanged?.call(newToken);
      await _register(newToken);
    });

    await _gateway.subscribeToAnnouncements();
    return (token: token, failure: failure);
  }

  Future<Failure?> _register(String token) async {
    final lastToken = await _devices.readLastRegisteredToken();
    if (lastToken == token) return null;

    final result = await _devices.register(fcmToken: token);
    return result.failure;
  }
}
