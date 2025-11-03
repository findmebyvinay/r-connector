import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';
import 'package:r_connector/core/constants/shared_pref_keys.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/services/local_storage/shared_pref_service.dart';

@lazySingleton
class BiometricSerivce {

final LocalAuthentication _auth= LocalAuthentication();
final SharedPrefsServices _prefs= getIt<SharedPrefsServices>();


Future<bool> canAuthenticate()async{
  final bool  can = await _auth.canCheckBiometrics;
  final bool isDeviceSupported= await _auth.isDeviceSupported();
  return can && isDeviceSupported;
}

Future<bool> authenticate({
  required String localizedReason
})async{

try{
final didAuthenticate= await _auth.authenticate(
  localizedReason: localizedReason,
  biometricOnly: true,);

  if(didAuthenticate){
    await _resetFailedAttempts();
  }
  else{
    await _incrementFailedAttempts();
  }
  return didAuthenticate;
} on PlatformException{
  await _incrementFailedAttempts();
  return false;
} 
}



Future<int> getFailedAttempts()async{
  return _prefs.getInt(key: SharedPrefKeys.biometricFailedAttempts)?? 0;
}



Future<void> _incrementFailedAttempts()async{
  final attempts= (await getFailedAttempts())+1;
  await _prefs.setInt(key: SharedPrefKeys.biometricFailedAttempts, value: attempts);
}


Future<void>_resetFailedAttempts()async{
  _prefs.removeSharedPrefsData(key: SharedPrefKeys.biometricFailedAttempts);
}


Future<void> enableBiometric()async{
  await _prefs.setBool(key: SharedPrefKeys.enableBiometric, value: true);
  await _resetFailedAttempts();
}

Future<void> disableBiometric()async{
  await _prefs.setBool(key: SharedPrefKeys.enableBiometric, value: false);
  await _resetFailedAttempts();
}

Future<bool> isBiometricEnabled()async{
  return _prefs.getBool(key: SharedPrefKeys.enableBiometric)?? false;
}
Future<bool> shouldForceEmailLogin()async{
  return await getFailedAttempts()>=3;
}
}