import '../../domain/entities/device_registration.dart';

class DeviceRegistrationModel extends DeviceRegistration {
  const DeviceRegistrationModel({
    required super.fcmToken,
    required super.platform,
  });

  Map<String, Object?> toJson() => {
    'fcm_token': fcmToken,
    'platform': platform,
  };

  DeviceRegistration toEntity() =>
      DeviceRegistration(fcmToken: fcmToken, platform: platform);
}
