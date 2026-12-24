import '../../../../core/failures.dart';
import '../entities/device_registration.dart';

abstract class DeviceRepository {
  Future<({DeviceRegistration? registration, Failure? failure})> register({
    required String fcmToken,
  });

  Future<String?> readLastRegisteredToken();
}
