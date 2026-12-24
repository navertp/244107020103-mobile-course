import 'dart:async';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/domain/entities/device_registration.dart';
import 'package:campus_notify/features/announcements/domain/repositories/device_repository.dart';
import 'package:campus_notify/features/announcements/domain/repositories/push_gateway.dart';
import 'package:campus_notify/features/announcements/domain/usecases/setup_push.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePushGateway implements PushGateway {
  FakePushGateway({this.granted = true, this.token = 'token-baru'});

  final bool granted;
  final String? token;
  int permissionCalls = 0;
  int subscribeCalls = 0;
  final _tokenController = StreamController<String>.broadcast();

  @override
  Future<bool> requestPermission() async {
    permissionCalls++;
    return granted;
  }

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get onTokenRefresh => _tokenController.stream;

  @override
  Future<void> subscribeToAnnouncements() async {
    subscribeCalls++;
  }

  Future<void> dispose() => _tokenController.close();
}

class FakeDeviceRepository implements DeviceRepository {
  FakeDeviceRepository({this.lastToken, this.failure});

  final String? lastToken;
  final Failure? failure;
  final List<String> registered = [];

  @override
  Future<String?> readLastRegisteredToken() async => lastToken;

  @override
  Future<({DeviceRegistration? registration, Failure? failure})> register({
    required String fcmToken,
  }) async {
    if (failure != null) {
      return (registration: null, failure: failure);
    }
    registered.add(fcmToken);
    return (
      registration: DeviceRegistration(fcmToken: fcmToken, platform: 'android'),
      failure: null,
    );
  }
}

void main() {
  test('izin ditolak tidak mendaftarkan token', () async {
    final gateway = FakePushGateway(granted: false);
    addTearDown(gateway.dispose);
    final devices = FakeDeviceRepository();

    final result = await SetupPush(gateway, devices).call();

    expect(result.token, isNull);
    expect(result.failure, isA<LocalFailure>());
    expect(devices.registered, isEmpty);
    expect(gateway.subscribeCalls, 0);
  });

  test('token sama dengan yang terakhir terdaftar tidak POST ulang', () async {
    final gateway = FakePushGateway(token: 'token-sama');
    addTearDown(gateway.dispose);
    final devices = FakeDeviceRepository(lastToken: 'token-sama');

    final result = await SetupPush(gateway, devices).call();

    expect(result.failure, isNull);
    expect(devices.registered, isEmpty);
    expect(gateway.subscribeCalls, 1);
  });

  test('token baru didaftarkan lalu subscribe topik', () async {
    final gateway = FakePushGateway(token: 'token-baru');
    addTearDown(gateway.dispose);
    final devices = FakeDeviceRepository(lastToken: 'token-lama');

    final result = await SetupPush(gateway, devices).call();

    expect(result.token, 'token-baru');
    expect(result.failure, isNull);
    expect(devices.registered, ['token-baru']);
    expect(gateway.subscribeCalls, 1);
  });

  test('gagal mendaftar tidak menggagalkan subscribe', () async {
    final gateway = FakePushGateway(token: 'token-baru');
    addTearDown(gateway.dispose);
    final devices = FakeDeviceRepository(
      lastToken: 'token-lama',
      failure: const NetworkFailure('Tidak ada koneksi internet.'),
    );

    final result = await SetupPush(gateway, devices).call();

    expect(result.failure, isA<NetworkFailure>());
    expect(gateway.subscribeCalls, 1);
  });
}
