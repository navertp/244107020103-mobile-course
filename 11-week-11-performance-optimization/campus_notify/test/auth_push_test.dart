// Unit test fungsi murni dan pemetaan error tanpa Firebase sungguhan.
// Yang diuji: routeFromMessage, penyimpanan token palsu, dan friendlyMessage.

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/core/format.dart';
import 'package:campus_notify/features/announcements/data/models/device_registration_model.dart';
import 'package:campus_notify/features/announcements/domain/entities/device_registration.dart';
import 'package:campus_notify/routes.dart';
import 'package:campus_notify/shared/network/api_errors.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTokenStore {
  String? access;
  String? refresh;

  bool get isLoggedIn => access != null && access!.isNotEmpty;

  void save({required String a, required String r}) {
    access = a;
    refresh = r;
  }

  void clear() {
    access = null;
    refresh = null;
  }
}

DioException _fakeDioError(DioExceptionType type, {int? statusCode}) {
  final opts = RequestOptions(path: '/test');
  return DioException(
    requestOptions: opts,
    type: type,
    response: statusCode != null
        ? Response(requestOptions: opts, statusCode: statusCode)
        : null,
  );
}

void main() {
  // Group 1: routeFromMessage (lib/core/format.dart).
  group('routeFromMessage', () {
    test('data kosong -> kembalikan kRouteHome (/)', () {
      expect(routeFromMessage({}), equals(kRouteHome));
    });

    test("route tanpa slash awal -> ditambahkan '/'", () {
      expect(
        routeFromMessage({'route': 'pengumuman/3'}),
        equals('/pengumuman/3'),
      );
    });

    test('route dengan slash awal -> tidak berubah', () {
      expect(
        routeFromMessage({'route': '/pengumuman/3'}),
        equals('/pengumuman/3'),
      );
    });

    test('route string kosong -> kembalikan /', () {
      expect(routeFromMessage({'route': ''}), equals('/'));
    });

    test('route null explicit -> kembalikan /', () {
      expect(
        routeFromMessage(const <String, dynamic>{'route': null}),
        equals('/'),
      );
    });

    test('route kRouteLogin -> dikembalikan tanpa modifikasi', () {
      expect(routeFromMessage({'route': kRouteLogin}), equals('/login'));
    });

    test('data payload membawa id pengumuman', () {
      const data = {'route': '/pengumuman/3', 'id': '3'};
      expect(data['id'], '3');
      expect(routeFromMessage(data), '/pengumuman/3');
    });
  });

  // Group 2: announcementRoute (lib/routes.dart).
  group('announcementRoute', () {
    test('menghasilkan path /pengumuman/<id>', () {
      expect(announcementRoute('42'), '/pengumuman/42');
    });

    test('konsisten dengan kRouteAnnouncementPrefix', () {
      expect(
        announcementRoute('1').startsWith(kRouteAnnouncementPrefix),
        isTrue,
      );
    });
  });

  // Group 3: FakeTokenStore, simulasi auth state tanpa plugin.
  group('FakeTokenStore - simulasi auth state', () {
    test('isLoggedIn true saat access token ada', () {
      final store = FakeTokenStore()..access = 'mock-access';
      expect(store.isLoggedIn, isTrue);
    });

    test('isLoggedIn false setelah logout (clear)', () {
      final store = FakeTokenStore()
        ..access = 'mock-access'
        ..clear();
      expect(store.isLoggedIn, isFalse);
    });

    test('isLoggedIn false saat access null', () {
      final store = FakeTokenStore();
      expect(store.isLoggedIn, isFalse);
    });

    test('refresh gagal (kosong) -> sesi harus dibersihkan', () {
      final store = FakeTokenStore()
        ..access = 'old-access'
        ..refresh = '';

      // Simulasi api_client: refresh token kosong berarti sesi dibersihkan.
      final needsLogin = (store.refresh ?? '').isEmpty;
      if (needsLogin) store.clear();

      expect(store.isLoggedIn, isFalse);
      expect(needsLogin, isTrue);
    });

    test('save() menyimpan access dan refresh', () {
      final store = FakeTokenStore();
      store.save(a: 'acc', r: 'ref');
      expect(store.access, 'acc');
      expect(store.refresh, 'ref');
    });
  });

  // Group 4: friendlyMessage dan failureFromDio
  // (lib/shared/network/api_errors.dart).
  group('friendlyMessage', () {
    test('401 -> pesan sesi berakhir', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 401);
      expect(friendlyMessage(err), contains('Sesi'));
    });

    test('403 -> pesan tidak memiliki akses', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 403);
      expect(friendlyMessage(err), contains('akses'));
    });

    test('404 -> pesan data tidak ditemukan', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 404);
      expect(friendlyMessage(err), contains('tidak ditemukan'));
    });

    test('422 -> pesan data tidak valid', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 422);
      expect(friendlyMessage(err), contains('tidak valid'));
    });

    test('500 -> pesan kesalahan server', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 500);
      expect(friendlyMessage(err), contains('server'));
    });

    test('connectionTimeout -> pesan jaringan', () {
      final err = _fakeDioError(DioExceptionType.connectionTimeout);
      expect(friendlyMessage(err), contains('jaringan'));
    });

    test('receiveTimeout -> pesan jaringan', () {
      final err = _fakeDioError(DioExceptionType.receiveTimeout);
      expect(friendlyMessage(err), contains('jaringan'));
    });

    test('connectionError (offline) -> pesan koneksi internet', () {
      final err = _fakeDioError(DioExceptionType.connectionError);
      expect(friendlyMessage(err), contains('internet'));
    });
  });

  group('failureFromDio', () {
    test('401 -> NetworkFailure dengan pesan sesi berakhir', () {
      final err = _fakeDioError(DioExceptionType.badResponse, statusCode: 401);
      final failure = failureFromDio(err);
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, contains('Sesi'));
    });

    test('connectionError -> NetworkFailure dengan pesan koneksi', () {
      final err = _fakeDioError(DioExceptionType.connectionError);
      final failure = failureFromDio(err);
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, contains('internet'));
    });

    test('message tidak kosong untuk semua tipe error', () {
      final types = [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
        DioExceptionType.unknown,
      ];
      for (final t in types) {
        final failure = failureFromDio(_fakeDioError(t));
        expect(
          failure.message,
          isNotEmpty,
          reason: 'Tipe $t punya pesan kosong',
        );
      }
    });
  });

  // Group 5: shortToken (lib/core/format.dart) & DeviceRegistrationModel.
  group('shortToken', () {
    test('null atau kosong -> kembalikan -', () {
      expect(shortToken(null), '-');
      expect(shortToken(''), '-');
    });

    test('<= 12 karakter -> tidak dipotong', () {
      expect(shortToken('abc123456789'), 'abc123456789');
    });

    test('> 12 karakter -> dipotong 12 karakter + elipsis', () {
      expect(shortToken('cRr9fNqZSwKT123456789'), 'cRr9fNqZSwKT…');
    });
  });

  group('DeviceRegistrationModel', () {
    test('toJson dan toEntity memetakan field dengan benar', () {
      const model = DeviceRegistrationModel(
        fcmToken: 'tok-123',
        platform: 'android',
      );
      expect(model.toJson(), {'fcm_token': 'tok-123', 'platform': 'android'});
      final entity = model.toEntity();
      expect(entity, isA<DeviceRegistration>());
      expect(entity.runtimeType, DeviceRegistration);
      expect(entity.fcmToken, 'tok-123');
      expect(entity.platform, 'android');
    });
  });
}
