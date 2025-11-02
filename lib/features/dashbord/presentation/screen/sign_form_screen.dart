import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:r_connector/core/common/abs_normal_state.dart';
import 'package:r_connector/core/constants/app_constants.dart';
import 'package:r_connector/core/constants/enum.dart';
import 'package:r_connector/core/extension/widget_extensions.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/utils/app_toast.dart';
import 'package:r_connector/features/dashbord/presentation/cubit/pdf_cubit.dart';
import 'package:r_connector/features/dashbord/presentation/cubit/sign_cubit.dart';
import 'package:r_connector/widget/app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:r_connector/widget/button_widget.dart';
import 'package:r_connector/widget/dropdown_widget.dart';
import 'package:r_connector/widget/text_field_widget.dart';

class SignFormScreen extends StatefulWidget {
  const SignFormScreen({super.key});

  @override
  State<SignFormScreen> createState() => _SignFormScreenState();
}

class _SignFormScreenState extends State<SignFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final signPage = ValueNotifier<String>(SignPage.all);
  final certificateFileSource = ValueNotifier<String>(
    FileCertificatType.CER_OFFLINE_PATH,
  );
  final stampSource = ValueNotifier<String>(
    FileCertificatType.CER_OFFLINE_PATH,
  );
  final qrImageSource = ValueNotifier<String>(
    FileCertificatType.CER_OFFLINE_PATH,
  );
  final unsignedSource = ValueNotifier<String>(
    FileCertificatType.CER_OFFLINE_PATH,
  );
  final publicCertificateFileSource = ValueNotifier<String>(
    FileCertificatType.CER_OFFLINE_PATH,
  );
  final stampRoText = ValueNotifier<String>('');
  final List<String> _stamporTexxt = [StampOrText.stamp, StampOrText.text];
  final List<String> _signPage = [
    SignPage.all,
    SignPage.first,
    SignPage.last,
    SignPage.odd,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(showBackButton: true, title: 'Sign Form'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: signPage,
                builder: (_, value, __) {
                  return DropdownWidget<String>(
                    showSearchBox: false,
                    lable: 'Select Page',
                    selectedItem: value.isNotEmpty ? value : null,
                    items: (filter, loadProps) => _signPage,
                    validator: (v) {
                      if ((v ?? '').isEmpty || v == null) {
                        return 'Please select Value';
                      } else {
                        return null;
                      }
                    },
                    onChanged: (value) {
                      signPage.value = value ?? '';
                    },
                  ).padBottom(bottom: 10.h);
                },
              ),

              ValueListenableBuilder(
                valueListenable: stampRoText,
                builder: (_, value, __) {
                  return DropdownWidget<String>(
                    showSearchBox: false,
                    lable: 'Stamp / Text',
                    selectedItem: value.isNotEmpty ? value : null,
                    items: (filter, loadProps) => _stamporTexxt,
                    validator: (v) {
                      if ((v ?? '').isEmpty || v == null) {
                        return 'Please select Value';
                      } else {
                        return null;
                      }
                    },
                    onChanged: (value) {
                      stampRoText.value = value ?? '';
                    },
                  ).padBottom(bottom: 10.h);
                },
              ),
              TextFieldWidget(
                labelText: 'Certificate Password',
                hintText: 'Enter Password',
                controller: _password,
                isPassword: true,
                validator: (value) {
                  if ((value ?? '').isEmpty || value == null) {
                    return 'Please enter password';
                  } else {
                    return null;
                  }
                },
                keyboardType: TextInputType.text,
              ).padBottom(),
              BlocListener<SignCubit, AbsNormalState>(
                listener: (context, state) {
                  if(state.absNormalStatus==AbsNormalStatus.SUCCESS){
                    AppToasts.showToast(message: state.data ?? 'Signed Successfully',toastType: ToastType.SUCCESS);
                  }
                  else if(state.absNormalStatus==AbsNormalStatus.ERROR){
                    AppToasts.showToast(message: state.failure?.message ?? 'Sign Failed',toastType: ToastType.ERROR);
                  }
                },
                child: BlocBuilder<SignCubit, AbsNormalState>(
                  builder: (context, state) {
                    return ButtonWidget(
                      isLoading:
                          state.absNormalStatus == AbsNormalStatus.LOADING,
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          final filePath =
                              getIt<PdfCubit>().state.data?.fileName ?? '';
                          getIt<SignCubit>().signPost(
                            filePath: filePath,
                            signPage: signPage.value,
                            certificateFileSource: certificateFileSource.value,
                            stampSource: stampSource.value,
                            qrImageSource: qrImageSource.value,
                            unsignedSource: unsignedSource.value,
                            publicCertificateFileSource:
                                publicCertificateFileSource.value,
                            stampRoText: stampRoText.value,
                            password: _password.text.trim(),
                          );

                        }
                      },
                      lable: 'Sign',
                      horizontal: 0.w,
                    );
                  },
                ),
              ),
            ],
          ).padAll(),
        ),
      ),
    );
  }
}
