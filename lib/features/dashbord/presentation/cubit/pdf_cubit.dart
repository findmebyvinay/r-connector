// ignore_for_file: public_member_api_docs, sort_constructors_first


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:r_connector/core/common/abs_normal_state.dart';
import 'package:r_connector/core/common/failure_state.dart';
import 'package:r_connector/core/constants/enum.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/utils/debug_log_utils.dart';
import 'package:r_connector/features/dashbord/domain/model/pdf_model.dart';
import 'package:r_connector/features/dashbord/domain/repo/repo.dart';

@lazySingleton
class PdfCubit extends Cubit<AbsNormalState<PdfModel>> {
  PdfCubit() : super(AbsNormalInitialState<PdfModel>());

  void reset() => emit(AbsNormalInitialState<PdfModel>());

  void getPdf({required String filePath}) async {
    emit(
      state.copyWith(
        absNormalStatus: AbsNormalStatus.LOADING,
        data: PdfModel(fileName: filePath),
      ),
    );

    final file = await getIt<DashboardRepo>().fetchPdfData(filePath: filePath);

    if (file != null) {
      emit(
        state.copyWith(
          absNormalStatus: AbsNormalStatus.SUCCESS,
          data: PdfModel(pdfFile: file, fileName: filePath),
        ),
      );
    } else {
      emit(
        state.copyWith(
          absNormalStatus: AbsNormalStatus.ERROR,
          failure: Failure(message: 'Failed to fetch PDF'),
          data: PdfModel(fileName: filePath),
        ),
      );
    }
  }

  void  setSelectedRect(PdfRectangle?  rect){
    DebugLoggerService.log(
      'Selected: $rect',
      level: LogLevel.info,
      );
      final current=state.data;
      if(current==null)return;
    emit(state.copyWith(
      data: current.copyWith(selectedRect: rect)
    ));
  }

  void clearSelectedRect(){
    DebugLoggerService.log(
      'Clearing selected rect',
      level:LogLevel.info,
    );
    final current= state.data;
    if(current==null) return;
    emit(state.copyWith(
      data: PdfModel(
        pdfFile: current.pdfFile,
        fileName: current.fileName,
        selectedRect: null,
      ))
    );
     DebugLoggerService.log(
      'Rect cleared. New state: ${state.data?.selectedRect}',
      level: LogLevel.info,
    );
  }

  @override
void onChange(Change<AbsNormalState<PdfModel>> change) {
  super.onChange(change);
  DebugLoggerService.log('PdfCubit instance: $this',level: LogLevel.info);
  DebugLoggerService.log('selectedRect: ${change.nextState.data?.selectedRect}',level: LogLevel.info);
  
}
}

