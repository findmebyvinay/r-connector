import 'dart:async';

import 'package:r_connector/core/common/failure_state.dart';
import 'package:r_connector/core/constants/enum.dart';
import 'package:r_connector/core/constants/shared_pref_keys.dart';
import 'package:r_connector/core/flavor/get_env_config.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:r_connector/core/routes/routes_name.dart';
import 'package:r_connector/core/services/bio_metric/biometric_serivce.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/services/local_storage/shared_pref_service.dart';
import 'package:r_connector/core/services/navigation_service.dart';
import 'package:r_connector/core/utils/debug_log_utils.dart';
import 'package:r_connector/features/auth/domain/repo/auth_repo.dart';

import '../../../../core/common/abs_normal_state.dart';
import '../../domain/model/user_model.dart';

part 'login_event.dart';
part 'login_state.dart';

@lazySingleton
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepo _authRepo= getIt<AuthRepo>();
  final SharedPrefsServices _prefs= getIt<SharedPrefsServices>();
  final BiometricSerivce _biometric= getIt<BiometricSerivce>();

  LoginBloc() : super(LoginInitial()) {
    on<LoginResetEvent>((_, emit) => emit(LoginInitial()));
    on<LoginSubmitEvent>(_handleLogin);
    on<CheckBiometricAvailabilityEvent>(_checkBiometricAvailability);
    on<AttemptBiometricSuppotEvent>(_attemptBiometricLogin);
    on<EnableBiometricSupportEvent>(_enableBiometricSetup);
  }

  Future<void> _handleLogin(
    LoginSubmitEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(loginState: const AbsNormalLoadingState<UserModel>()));

    final userName = GetEnvConfig.userName;
    final password = GetEnvConfig.password;

    if (userName == event.email && password == event.password) {
      final authToken = event.email + event.password;
      getIt<SharedPrefsServices>().setString(
        key: SharedPrefKeys.tokenKey,
        value: authToken,
      );
      final biometricEnabled= await _biometric.isBiometricEnabled();
      if(!biometricEnabled && await _authRepo.canUseBiometric()){
        DebugLoggerService.log('can use biometric but is not enabled');
        emit(BiometricSetupPromptState(loginState: state.loginState.copyWith(absNormalStatus: AbsNormalStatus.SUCCESS,data: UserModel())));
      }
      else{
        getIt<NavigationService>().pushNamedAndRemoveUntil(
        RoutesName.dashboard,
        false,
      );
        emit(
        state.copyWith(
          loginState: state.loginState.copyWith(
            absNormalStatus: AbsNormalStatus.SUCCESS,
          ),
        ),
      );
      }
    
    } else {
      emit(
        state.copyWith(
          loginState: state.loginState.copyWith(
            absNormalStatus: AbsNormalStatus.ERROR,
            failure: Failure(message: "Invalid credentials"),
          ),
        ),
      );
    }
  }

  Future<void> _checkBiometricAvailability(CheckBiometricAvailabilityEvent event,Emitter<LoginState>emit)async{
    final isSupported= await _authRepo.canUseBiometric();
    final isEnabled= await _biometric.isBiometricEnabled();
    if(isSupported && isEnabled &&  _prefs.sharedPreferences.containsKey(SharedPrefKeys.tokenKey)){
      DebugLoggerService.log('Supports Biometrics and enabled:$isSupported',level: LogLevel.info);
      add(AttemptBiometricSuppotEvent());
    }
    else if(isSupported && !isEnabled && _prefs.sharedPreferences.containsKey(SharedPrefKeys.enableBiometric)){
      DebugLoggerService.log('Supports Biometrics and but not enabled:$isSupported,$isEnabled',level: LogLevel.info);
      emit(BiometricSetupPromptState(loginState: AbsNormalInitialState()));
    }
    else{
      emit(BiometricAvailableState(available: isSupported, loginState: AbsNormalInitialState()));
    }
  }
 Future<void> _attemptBiometricLogin(AttemptBiometricSuppotEvent event, Emitter<LoginState> emit)async{
  emit(state.copyWith(loginState: const AbsNormalLoadingState<UserModel>()));
  final success= await _authRepo.tryBiometricLogin();
  if(success && _prefs.sharedPreferences.containsKey(SharedPrefKeys.tokenKey)){
    DebugLoggerService.log('Biometrics attempt succesfull',level: LogLevel.info);
    getIt<NavigationService>().pushNamed(RoutesName.dashboard);
    emit(state.copyWith(
      loginState:state.loginState.copyWith(
        absNormalStatus: AbsNormalStatus.SUCCESS,
        data: UserModel()
      )
    ));
  }
  else{
    final attempts= await _biometric.getFailedAttempts();
    if(attempts>=3){
      DebugLoggerService.log('Attempt more than thrice ',level: LogLevel.info);
      emit(state.copyWith(  
        loginState:state.loginState.copyWith(
          absNormalStatus: AbsNormalStatus.ERROR,
          failure: Failure(message: 'Too many failed attempts. Use Email/password')
        )
      ));
    }
  }
 }
  Future<void> _enableBiometricSetup(EnableBiometricSupportEvent event, Emitter<LoginState> emit)async{
    final bool success= await _authRepo.tryBiometricLogin();
    if(success){
      DebugLoggerService.log('Successfully enabled biometrics',level: LogLevel.success);
      await _authRepo.enableBiometricAfterLogin();
      getIt<NavigationService>().pushNamed(RoutesName.dashboard);
      emit(state.copyWith(loginState: state.loginState.copyWith(absNormalStatus: AbsNormalStatus.SUCCESS,data: UserModel())));
    }
    else{
      emit(state.copyWith(loginState: state.loginState.copyWith(absNormalStatus: AbsNormalStatus.ERROR,failure: Failure(message: 'Biometric setup Failed'))));
    }
  }
}
