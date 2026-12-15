import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config.dart';
import '../../app/providers.dart';

/// Builds the single Dio instance for the PravaGO REST API.
///
/// Phase 1 makes no network calls from the UI: the app is fully usable
/// without a deployed backend. Auth interceptors arrive in Phase 2.
Dio buildApiClient(AppConfig config) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      responseType: ResponseType.json,
      headers: {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(_HttpsOnlyInterceptor(config));
  return dio;
}

final apiClientProvider = Provider<Dio>(
  (ref) => buildApiClient(ref.watch(appConfigProvider)),
);

/// Defence in depth: refuse non-HTTPS requests outside dev even if a full
/// URL is passed to a single request.
class _HttpsOnlyInterceptor extends Interceptor {
  _HttpsOnlyInterceptor(this._config);

  final AppConfig _config;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_config.isDev && options.uri.scheme != 'https') {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: 'Blocked non-HTTPS request outside the dev flavour',
        ),
      );
      return;
    }
    handler.next(options);
  }
}
