import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/services.dart';

import '../config/app_config.dart';

Dio buildPinnedDio(List<int> pinnedCaBytes, {String baseUrl = apiBaseUrl}) {
  final validatedUri = enforceHttpsUri(baseUrl);
  final context = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(pinnedCaBytes);

  return Dio(
      BaseOptions(
        baseUrl: validatedUri.toString(),
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
      ),
    )
    ..httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient(context: context);
        client.badCertificateCallback = (cert, host, port) => false;
        return client;
      },
    );
}

Future<Dio> loadAssetPinnedDio({
  String assetPath = 'assets/certs/api_ca.pem',
  String baseUrl = apiBaseUrl,
}) async {
  final data = await rootBundle.load(assetPath);
  return buildPinnedDio(data.buffer.asUint8List(), baseUrl: baseUrl);
}
