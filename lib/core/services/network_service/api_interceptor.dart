import 'package:dio/dio.dart';

import '../get_it/service_locator.dart';
import '../local_storage/shared_pref_data.dart';

class ApiInterceptor extends Interceptor {
  ApiInterceptor({this.dioInstance});

  final Dio? dioInstance;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: unused_local_variable
    String accessToken = getIt<SharedPrefData>().getAuthToken;

    // if (accessToken.isNotEmpty) {
    //   options.headers.putIfAbsent('Authorization', () => 'Bearer $accessToken');
    // }
    return super.onRequest(options, handler);
  }
}
