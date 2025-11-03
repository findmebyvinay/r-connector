import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:r_connector/core/constants/enum.dart';
import 'package:r_connector/core/services/navigation_service.dart';
import 'package:r_connector/core/utils/app_alert_dialog.dart';
import 'package:r_connector/core/utils/app_toast.dart';
import 'package:r_connector/features/auth/presentation/login_bloc/login_bloc.dart';
import 'package:r_connector/features/auth/presentation/screen/login_screen.dart';
import 'package:r_connector/features/dashbord/presentation/screen/dashboard.dart';
import 'package:flutter/material.dart';

import 'core/services/get_it/service_locator.dart';
// import 'features/auth/presentation/screen/login_screen.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  String? token;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loginBloc = getIt<LoginBloc>();
      loginBloc.add(CheckBiometricAvailabilityEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if( state.loginState.absNormalStatus==AbsNormalStatus.SUCCESS){
              DashBoard();
            }
            if(state.loginState is BiometricSetupPromptState){
              _showBiometricSetupDialog(context);
            }
            if(state.loginState.absNormalStatus==AbsNormalStatus.ERROR){
              AppToasts.showToast(message: 'Too many Failed attempts',toastType: ToastType.ERROR);
            }
          },
          child:BlocBuilder<LoginBloc,LoginState>(
            builder: (context,state){
              if(state.loginState.absNormalStatus==AbsNormalStatus.LOADING){
              return const Scaffold(
                body: Center(child: CircularProgressIndicator(),),
              );
              }
              return const LoginScreen();
            },
            ) );
  }

  void _showBiometricSetupDialog(BuildContext context){
    AppAlertDialog.showAlertDialog(
      context,
       lable: 'Enable Biometric Login?',
       message: 'Use Face ID or Fingerprint for Faster login next time',
       buttonLable: 'Enable',
       okTap: (){
       getIt<LoginBloc>().add(EnableBiometricSupportEvent());
       },
       secondbuttonLable: 'Not Now',
        cancelTap: (){
           getIt<NavigationService>().safePop();
          
        }
       );
  }
}
