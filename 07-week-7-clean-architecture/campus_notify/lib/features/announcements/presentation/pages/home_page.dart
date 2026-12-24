import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/push_providers.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(pushTokenProvider.notifier).setup());
    });
  }

  @override
  Widget build(BuildContext context) {
    final token = ref.watch(pushTokenProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: ListTile(
        leading: const Icon(Icons.vpn_key_outlined),
        title: const Text('FCM token (terpotong)'),
        subtitle: Text(shortToken(token)),
      ),
    );
  }
}
