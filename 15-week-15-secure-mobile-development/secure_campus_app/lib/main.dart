import 'package:flutter/material.dart';

import 'presentation/security_home_page.dart';
import 'security/screen_security.dart';
import 'security/session_manager.dart';
import 'security/token_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    SecureCampusApp(
      sessionManager: SessionManager(SecureTokenStore()),
      screenSecurity: PlatformScreenSecurity(),
    ),
  );
}

class SecureCampusApp extends StatelessWidget {
  const SecureCampusApp({
    super.key,
    required this.sessionManager,
    required this.screenSecurity,
    this.pinProbeOverride,
  });

  final SessionManager sessionManager;
  final ScreenSecurityController screenSecurity;
  final Future<String> Function()? pinProbeOverride;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SecurityHomePage(
        sessionManager: sessionManager,
        screenSecurity: screenSecurity,
        pinProbeOverride: pinProbeOverride,
      ),
    );
  }
}
