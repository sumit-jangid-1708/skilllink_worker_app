import 'dart:async';

import 'package:get/get.dart';

import '../../data/app_exceptions.dart';
import '../../data/storage/app_storage.dart';
import '../../models/technician_profile_model.dart';
import '../../res/routes/routes_names.dart';
import '../services/auth_service.dart';

class SplashController extends GetxController {
  final AuthService authService;

  SplashController({AuthService? service})
    : authService = service ?? AuthService();

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer(const Duration(seconds: 1), _navigateToNext);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _navigateToNext() async {
    if (!AppStorage.hasToken()) {
      Get.offAllNamed(RouteName.loginScreen);
      return;
    }
    try {
      final me = await authService.getCurrentUserApi();
      if (me is! Map || me['role'] != 'technician' || me['is_active'] != true) {
        await AppStorage.removeToken();
        Get.offAllNamed(RouteName.loginScreen);
        return;
      }
      final profileJson = me['profile'] is Map && me['profile'] != null
          ? me['profile']
          : await authService.getTechnicianProfileApi();
      final profile = TechnicianProfileModel(
        Map<String, dynamic>.from(profileJson as Map),
      );
      Get.offAllNamed(
        profile.missingEditableFields.isEmpty
            ? RouteName.dashboardScreen
            : RouteName.setupProfileScreen,
      );
    } on UnauthorizedException {
      await AppStorage.removeToken();
      Get.offAllNamed(RouteName.loginScreen);
    } catch (_) {
      // Keep a saved session for transient network errors; the dashboard will show API errors.
      Get.offAllNamed(RouteName.dashboardScreen);
    }
  }
}
