import 'package:get/get.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/auth_api_service.dart';
import 'package:flutter_practice_sr_level/data/repositories/auth_repository_impl.dart';
import 'package:flutter_practice_sr_level/domain/repositories/auth_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthApiService(), fenix: true);
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        Get.isRegistered<AuthApiService>()
            ? Get.find<AuthApiService>()
            : AuthApiService(),
      ),
      fenix: true,
    );
  }
}
