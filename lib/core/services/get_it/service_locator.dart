// ignore_for_file: unused_import, dangling_library_doc_comments


///====Run this code to generate service_locator_config file====////
//flutter pub run build_runner build --delete-conflicting-outputs
import 'package:r_connector/core/services/get_it/service_locator.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init', // default
  preferRelativeImports: true, // default
  asExtension: true, // default
  usesNullSafety: true, // default
)
Future<void> configureDependencies() async => getIt.init();
