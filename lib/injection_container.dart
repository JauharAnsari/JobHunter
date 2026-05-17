import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/data/datasources/auth_api_service.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

import 'features/jobs/data/datasources/job_api_service.dart';
import 'features/jobs/data/repositories/job_repository_impl.dart';
import 'features/jobs/domain/repositories/job_repository.dart';
import 'features/jobs/presentation/bloc/job_bloc.dart';
import 'features/jobs/presentation/bloc/preferences_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => prefs);

  // 1. SINGLETON DIO INSTANCE (No Cookies)
  final dio = Dio(BaseOptions(
    baseUrl: "http://api.filmylog.com",
    contentType: "application/json",
    receiveDataWhenStatusError: true,
  ));

  // 2. BEARER TOKEN INTERCEPTOR (Explicitly set Authorization header)
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      // Don't send token during login/register
      if (!options.path.contains('loginProfile') && !options.path.contains('register')) {
        final token = prefs.getString('accessToken');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }
      return handler.next(options);
    },
    onResponse: (response, handler) async {
      // SAVE TOKENS ON LOGIN SUCCESS (Before navigation)
      if (response.requestOptions.path.contains('loginProfile')) {
        if (response.data is Map) {
          final data = response.data['data'];
          if (data is Map) {
            final access = data['accessToken'];
            final refresh = data['refreshToken'];
            if (access != null) {
              await prefs.setString('accessToken', access);
              print("🔑 Access Token Saved");
            }
            if (refresh != null) {
              await prefs.setString('refreshToken', refresh);
            }
          }
        }
      }
      return handler.next(response);
    },
    onError: (DioException e, handler) async {
      // Automatic Token Refresh Logic (Stay robust)
      if (e.response?.statusCode == 401) {
        final refreshToken = prefs.getString('refreshToken');
        if (refreshToken != null) {
          try {
            final refreshResponse = await Dio().post(
              "http://api.filmylog.com/users/profAuth/refreshToken",
              data: {"refreshToken": refreshToken},
            );
            if (refreshResponse.statusCode == 200) {
              final newAccess = refreshResponse.data['data']?['accessToken'];
              if (newAccess != null) {
                await prefs.setString('accessToken', newAccess);
                e.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
                final retryResponse = await dio.request(
                  e.requestOptions.path,
                  options: Options(method: e.requestOptions.method, headers: e.requestOptions.headers),
                  data: e.requestOptions.data,
                );
                return handler.resolve(retryResponse);
              }
            }
          } catch (_) {}
        }
      }
      return handler.next(e);
    },
  ));

  dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));

  sl.registerLazySingleton(() => dio);

  // Features - Auth
  sl.registerFactory(() => AuthBloc(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => AuthApiService(sl()));

  // Features - Jobs
  sl.registerFactory(() => JobBloc(repository: sl()));
  sl.registerFactory(() => PreferencesBloc(repository: sl()));
  sl.registerLazySingleton<JobRepository>(() => JobRepositoryImpl(sl()));
  sl.registerLazySingleton(() => JobApiService(sl()));
}
