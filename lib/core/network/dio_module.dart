import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shopping_app/core/network/api_constants.dart';
import 'package:shopping_app/core/storage_helper/secure_storage_helper.dart';
import 'package:shopping_app/core/storage_helper/storage_key.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio provideDio(SecureStorageHelper secureStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(minutes: 1),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await secureStorage.getSecure(
            key: StorageKey.userToken,
          );

          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          } else {
            options.headers.remove("Authorization");
          }
          return handler.next(options);
        },
      ),
    );

    return dio;
  }
}
