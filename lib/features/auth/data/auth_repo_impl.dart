import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:r_connector/core/services/bio_metric/biometric_serivce.dart';

import '../../../core/constants/typedef.dart';
import '../../../core/services/get_it/service_locator.dart';
import '../../../core/services/network_service/api_request.dart';
import '../domain/repo/auth_repo.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl extends AuthRepo {
  static const String _baseUrl = "/ds";
  static const String _loginEndpoint = "$_baseUrl/login";
  final BiometricSerivce _biometric= getIt<BiometricSerivce>();
  @override
  FutureDynamicResponse login({
    required String email,
    required String password,
  }) {
    final formData = {"username": email, "password": password};
  return getIt<ApiRequest>().getResponse(
      endPoint: _loginEndpoint,
      apiMethods: ApiMethods.post,
      body: FormData.fromMap(formData),
    );
  }
  
  @override
  FutureBool canUseBiometric() async=> await _biometric.canAuthenticate();
  
  @override
  FutureVoid enableBiometricAfterLogin()async {
    await _biometric.enableBiometric();
  }
  
  @override
  FutureBool tryBiometricLogin() async{
    if(await _biometric.shouldForceEmailLogin()) return false;
    return await _biometric.authenticate(localizedReason: 'Authenticate to login');
  }
}
