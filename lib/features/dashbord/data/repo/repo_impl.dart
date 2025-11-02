import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:r_connector/core/constants/app_constants.dart';
import 'package:r_connector/core/constants/typedef.dart';
import 'package:r_connector/core/services/get_it/service_locator.dart';
import 'package:r_connector/core/services/network_service/api_request.dart';
import 'package:r_connector/core/utils/debug_log_utils.dart';
import 'package:r_connector/features/dashbord/domain/repo/repo.dart';
import 'package:r_connector/features/dashbord/presentation/cubit/pdf_cubit.dart';

@LazySingleton(as: DashboardRepo)
class DashboardRepoImpl extends DashboardRepo {
  static const String _getFile = ':8081/user-list/view/1';
  static const String _postSign = ':8080/ds/sign';
  static const String _getPdf=':8080/ds/temp/sign/view';

  @override
  FutureDynamicResponse getFile() async {
    return getIt<ApiRequest>().getResponse(
      endPoint: _getFile,
      apiMethods: ApiMethods.get,
    );
  }

  @override
  FutureDynamicResponse postSign({
    required String filePath,
    required String signPage,
    required String certificateFileSource,
    required String stampSource,
    required String qrImageSource,
    required String unsignedSource,
    required String publicCertificateFileSource,
    required String stampRoText,
    required String password,
  }) async {
 
    final  pdfState=getIt<PdfCubit>().state;
    final rect= pdfState.data?.selectedRect;

    final coordinates= rect?.toJson();
    
    final data = {
      "certificateFileSource": certificateFileSource,
      "certificatePath": "/home/yenya/ds/PROD/test2.p12",
      "certificatePassword": password,
      "publicCertificateFileSource":publicCertificateFileSource,
      "publicCertificatePath": "/home/yenya/ds/PROD/test2.p7b",
      "coordinates": coordinates,
      "signPage": signPage,
      "lastPage": 0,
      "textOrStamp": stampRoText == StampOrText.stamp ? 1 : 0,
      "stampSource": stampSource,
      "stampFilePath": "/home/yenya/ds/stamp/stamp.png",
      "unsignedSource": unsignedSource,
      "unsignedFilePath": filePath,
      "qrImageSource": qrImageSource,
      "qrImageFilePath": "/home/yenya/ds/stamp/stamp.png",
      "qrCoordinateX": 0,
      "qrCoordinateY": 0,
      "reasonOfSignature": "reasonOfSignature_ae701f055d25",
      "contactOfSignature": "contactOfSignature_5b96e1ee773e",
      "locationOfSignature": "locationOfSignature_324271c58d3b",
      "automateSignature": false,
      "signatureImageDetails": {
        "param0": "param0_85cc7b6e77fc",
        "param1": "param1_feaaed0cf03e",
        "param2": "param2_be3bb4cca979",
        "param3": "param3_e4374f4dd07d",
        "param4": "param4_2e249c802c66",
        "param5": "param5_b3b07a28f8a3",
      },
    };

    DebugLoggerService.log('data for sign form :$data',level: LogLevel.info);
    return getIt<ApiRequest>().getResponse(
      endPoint: _postSign,
      apiMethods: ApiMethods.post,
      body: data,
    );
  }

  @override
Future<Uint8List?> fetchPdfData({required String filePath}) async {
    final result = await getIt<ApiRequest>().downloadBytes(
      endPoint: _getPdf,
      method: ApiMethods.post,
      body: {"filePath": filePath},
      options: Options(
        headers: {'Content-Type': 'application/json'},
      ),
    );

    return result.fold(
      (bytes) => bytes,               
      (failure) {
        DebugLoggerService.log(
          'Failed to load PDF: ${failure.message} (code: ${failure.statusCode})',
          level: LogLevel.error,
        );
        return null;                  
      },
    );
  }
}
