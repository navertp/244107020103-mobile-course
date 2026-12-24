import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'api_errors.dart';

typedef TokenRefresher = Future<String> Function(String refreshToken);

Dio buildApiClient({
  required TokenStore store,
  required TokenRefresher refreshToken,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example-campus-api.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final access = await store.readAccess();
        if (access != null) {
          options.headers['Authorization'] = 'Bearer $access';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        if (e.response?.statusCode == 401) {
          final refresh = await store.readRefresh();
          if (refresh == null) {
            return handler.reject(_withMessage(e, friendlyMessage(e)));
          }
          try {
            final renewed = await refreshToken(refresh);
            await store.save(access: renewed, refresh: refresh);
            final retry = await dio.fetch(
              e.requestOptions..headers['Authorization'] = 'Bearer $renewed',
            );
            return handler.resolve(retry);
          } catch (retryErr) {
            // Refresh ikut gagal: bersihkan sesi dan paksa login ulang.
            await store.clear();
            final message = retryErr is DioException
                ? friendlyMessage(retryErr)
                : friendlyMessage(e);
            return handler.reject(_withMessage(e, message));
          }
        }

        handler.next(e);
      },
    ),
  );
  return dio;
}

DioException _withMessage(DioException source, String message) {
  return DioException(
    requestOptions: source.requestOptions,
    message: message,
    type: source.type,
    response: source.response,
  );
}
