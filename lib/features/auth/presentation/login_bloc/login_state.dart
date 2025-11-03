part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  final AbsNormalState loginState;
  const LoginState({required this.loginState});

  LoginState copyWith({AbsNormalState? loginState}) {
    return LoginStateImpl(loginState: loginState ?? this.loginState);
  }

  @override
  List<Object?> get props => [loginState];
}

final class LoginStateImpl extends LoginState {
  const LoginStateImpl({required super.loginState});

  @override
  LoginState copyWith({AbsNormalState? loginState}) {
    return LoginStateImpl(loginState: loginState ?? this.loginState);
  }

  @override
  List<Object?> get props => [loginState];
}

final class LoginInitial extends LoginState {
  LoginInitial() : super(loginState: AbsNormalInitialState());
}


final class BiometricAvailableState extends LoginState{
  final bool available;
  const BiometricAvailableState({required this.available,required super.loginState});
  @override
  List<Object?> get props=>[available,loginState];
}

final class BiometricSetupPromptState extends LoginState{
  const BiometricSetupPromptState({required super.loginState});
  @override
  List<Object?> get props=>[loginState];
}