abstract class PushGateway {
  Future<bool> requestPermission();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Future<void> subscribeToAnnouncements();
}
