// features/dashbord/presentation/screens/pdf_viewer_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:r_connector/core/common/abs_normal_state.dart';
import 'package:r_connector/core/common/abs_normal_view.dart';
import 'package:r_connector/core/constants/app_colors.dart';
import 'package:r_connector/core/constants/enum.dart';
import 'package:r_connector/core/extension/widget_extensions.dart';
import 'package:r_connector/core/routes/routes_name.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/services/navigation_service.dart';
import 'package:r_connector/core/utils/app_toast.dart';
import 'package:r_connector/features/dashbord/domain/model/pdf_model.dart';
import 'package:r_connector/features/dashbord/presentation/cubit/pdf_cubit.dart';
import 'package:r_connector/features/dashbord/presentation/widget/pdf_marker_overlay.dart';
import 'package:r_connector/widget/app_bar_widget.dart';
import 'package:r_connector/widget/button_widget.dart';


class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final Completer<PDFViewController> _controller = Completer();
  int _currentPage = 1;
  final ValueNotifier<bool> _markingMode= ValueNotifier(false);

  @override
  void dispose() {
    super.dispose();
    _markingMode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(showBackButton: true, title: 'Mark Signature Area'),
      body: BlocBuilder<PdfCubit, AbsNormalState<PdfModel>>(
        builder: (context, state) {
          return AbsNormalView(
            absNormalStatus: state.absNormalStatus,
            data: state.data,
            onRetry: () => getIt<PdfCubit>().getPdf(filePath: state.data?.fileName ?? ''),
            child: state.data?.pdfFile == null
                ? const Center(child: Text("No PDF"))
                : _buildPdfWithMarker(state),
          );
        },
      ),
    );
  }

  Widget _buildPdfWithMarker(AbsNormalState<PdfModel> state) {
    final pdfData = state.data!.pdfFile!;
    final selectedRect= state.data?.selectedRect;
    return Stack(
      children: [
          PDFView(
            pdfData: pdfData,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: true,
            pageSnap: true,
            fitPolicy: FitPolicy.BOTH, 
            onRender: (_) => setState(() {}),
            onViewCreated: (c) => _controller.complete(c),
            onPageChanged: (page, _) => setState(() => _currentPage = page! + 1),
          ),ValueListenableBuilder<bool>
          (valueListenable: _markingMode, 
          builder: (context, isMarking, _){
            return isMarking?
              PdfMarkerOverlay(
          pdfData: pdfData, 
          currentPage: _currentPage, 
          onSelected: (rect){
          getIt<PdfCubit>().setSelectedRect(rect);
          AppToasts.showToast(message: 'Marked page: ${rect.page}');
          }):const SizedBox.shrink();
          }),
      
        
        ValueListenableBuilder(
          valueListenable: _markingMode,
          builder: (context, isMarking, _) {
            return Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                color: Colors.white.withValues(alpha: 0.9),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ButtonWidget(
                      lable: 'Mark',
                      onTap: selectedRect!=null?
                      ()=>AppToasts.showToast(message: 'Already Marked, clear first'):
                      ()=>_markingMode.value=true,
                      buttonColor: isMarking?AppColors.darkGreyColor:AppColors.primaryColor
                      ).padLeft(left: 12.w),
                    ButtonWidget(
                      onTap: () {
                        getIt<PdfCubit>().clearSelectedRect();
                        _markingMode.value=false;
                        AppToasts.showToast(message: 'Area Cleared',toastType: ToastType.SUCCESS);
                      },
                      lable: 'Clear',
            
                      horizontal: 8.w,
                    ),
                    SizedBox(width: 16.w),
                    ButtonWidget(
                      onTap: () {
                        final rect = getIt<PdfCubit>().state.data?.selectedRect;
                        if (rect == null) {
                          AppToasts.showToast(message: 'Please mark an area first',toastType: ToastType.INFO);
                          return;
                        }
                        getIt<NavigationService>().pushNamed(RoutesName.signFormScreen);
                      },
                      lable: 'Next',
                      horizontal: 8.w,
                    ),
                    
                ],
              ).padBottom(bottom: 20.h),
            ));
          }
        ),
      ],
    );
  }
}