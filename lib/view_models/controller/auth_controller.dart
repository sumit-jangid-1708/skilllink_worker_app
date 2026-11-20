import 'package:get/get.dart';

import '../../data/storage/app_storage.dart';
import '../../models/send_otp_model.dart';
import '../../models/verify_otp_model.dart';
import '../../models/technician_profile_model.dart';
import '../../data/app_exceptions.dart';
import '../../res/routes/routes_names.dart';
import '../../utils/utils.dart';
import '../services/auth_service.dart';
import 'base_controller.dart';

class AuthController extends GetxController with BaseController {
  final AuthService authService;

  AuthController({AuthService? service})
    : authService = service ?? AuthService();

  var isLoading = false.obs;

  // Send OTP Model variable
  final sendOtpModel = Rxn<SendOtpModel>();
  final verifyOtpModel = Rxn<VerifyOtpResponseModel>();

  void sendOtp(String phoneNumber) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      Map<String, dynamic> data = {'phone_number': phoneNumber};
      final response = await authService.sendOtpApi(data);
      sendOtpModel.value = SendOtpModel.fromJson(response);

      isLoading.value = false;
      // Show success toast
      Utils.successToast(
        sendOtpModel.value?.message ?? "OTP sent successfully",
      );
    } catch (e) {
      isLoading.value = false;
      handleError(e, onRetry: () => sendOtp(phoneNumber));
    }
  }

  void verifyOtp(String phoneNumber, String otp) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      Map<String, dynamic> data = {
        "phone_number": phoneNumber,
        "code": otp,
        "role": "technician",
      };
      final response = await authService.verifyOtpApi(data);
      VerifyOtpResponseModel model = VerifyOtpResponseModel.fromJson(response);

      if (model.user.role != 'technician') {
        throw FetchDataException(
          'This account is not registered as a technician',
        );
      }
      if (!model.user.isActive) {
        throw FetchDataException(
          'This worker account is inactive. Contact SkillLink support.',
        );
      }

      if (model.tokens.access.isEmpty) {
        throw FetchDataException(
          "Authentication failed: No access token received",
        );
      }
      // Save both access and refresh tokens
      await AppStorage.saveToken(
        model.tokens.access,
        refresh: model.tokens.refresh,
      );

      verifyOtpModel.value = model;

      Utils.successToast("Login Successful");
      final currentUser = await authService.getCurrentUserApi();
      if (currentUser is! Map ||
          currentUser['is_active'] != true ||
          currentUser['role'] != 'technician') {
        await AppStorage.removeToken();
        throw FetchDataException(
          'This technician account is inactive or unavailable.',
        );
      }
      final profileResponse =
          currentUser['profile'] is Map && currentUser['profile'] != null
          ? currentUser['profile']
          : await authService.getTechnicianProfileApi();
      final profile = TechnicianProfileModel(
        Map<String, dynamic>.from(profileResponse as Map),
      );
      isLoading.value = false;
      final needsSetup = profile.missingEditableFields.isNotEmpty;
      Get.offAllNamed(
        needsSetup ? RouteName.setupProfileScreen : RouteName.dashboardScreen,
      );
    } catch (e) {
      await AppStorage.removeToken();
      isLoading.value = false;
      handleError(e, onRetry: () => verifyOtp(phoneNumber, otp));
    }
  }
}
