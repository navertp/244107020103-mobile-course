import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/failures.dart';
import '../../../../core/format.dart';
import '../../../../shared/network/api_errors.dart';
import '../../../../shared/storage/token_store.dart';
import '../../domain/entities/device_registration.dart';
import '../../domain/repositories/device_repository.dart';
import '../models/device_registration_model.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this._dio, this._tokenStore);

  final Dio _dio;
  final TokenStore _tokenStore;

  static const _endpoint = '/api/devices';

  @override
  Future<String?> readLastRegisteredToken() => _tokenStore.readFcmToken();

  @override
  Future<({DeviceRegistration? registration, Failure? failure})> register({
    required String fcmToken,
  }) async {
    final registration = DeviceRegistrationModel(
      fcmToken: fcmToken,
      platform: Platform.isIOS ? 'ios' : 'android',
    );

    try {
      await _dio.post(_endpoint, data: registration.toJson());
      await _tokenStore.saveFcmToken(fcmToken);
      debugPrint('[FCM] token dikirim ke /devices (${shortToken(fcmToken)})');
      return (registration: registration.toEntity(), failure: null);
    } on DioException catch (e) {
      final failure = failureFromDio(e);
      debugPrint('[FCM] gagal kirim token ke /devices: ${failure.message}');
      return (registration: null, failure: failure);
    }
  }
}
