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

  Future<void> registerWithPassword({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await authService.registerApi({
        'full_name': fullName.trim(),
        'phone_number': phoneNumber.trim(),
        'email': email.trim(),
        'password': password,
        'confirm_password': confirmPassword,
        'role': 'technician',
      });
      await _finishPasswordLogin(response);
      Utils.successToast('Account created. Complete your technician profile.');
    } catch (e) {
      await AppStorage.removeToken();
      isLoading.value = false;
      handleError(
        e,
        onRetry: () => registerWithPassword(
          fullName: fullName,
          phoneNumber: phoneNumber,
          email: email,
          password: password,
          confirmPassword: confirmPassword,
        ),
      );
    }
  }

  Future<void> loginWithPassword({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      final response = await authService.loginApi({
        'email': email.trim(),
        'password': password,
        'role': 'technician',
      });
      await _finishPasswordLogin(response);
      Utils.successToast('Login successful');
    } catch (e) {
      await AppStorage.removeToken();
      isLoading.value = false;
      handleError(
        e,
        onRetry: () => loginWithPassword(email: email, password: password),
      );
    }
  }

  Future<void> _finishPasswordLogin(dynamic response) async {
    if (response is! Map ||
        response['tokens'] is! Map ||
        response['user'] is! Map) {
      throw FetchDataException(_authError(response));
    }
    final user = Map<String, dynamic>.from(response['user'] as Map);
    final tokens = Map<String, dynamic>.from(response['tokens'] as Map);
    final access = tokens['access'];
    if (user['role'] != 'technician' || user['is_active'] != true) {
      throw FetchDataException('This is not an active technician account.');
    }
    if (access is! String || access.isEmpty) {
      throw FetchDataException(
        'The server did not return a valid login session.',
      );
    }
    await AppStorage.saveToken(access, refresh: tokens['refresh'] as String?);

    final currentUser = await authService.getCurrentUserApi();
    if (currentUser is! Map ||
        currentUser['is_active'] != true ||
        currentUser['role'] != 'technician') {
      await AppStorage.removeToken();
      throw FetchDataException(
        'This technician account is inactive or unavailable.',
      );
    }
    final profileResponse = currentUser['profile'] is Map
        ? currentUser['profile']
        : await authService.getTechnicianProfileApi();
    final profile = TechnicianProfileModel(
      Map<String, dynamic>.from(profileResponse as Map),
    );
    isLoading.value = false;
    Get.offAllNamed(
      profile.missingEditableFields.isNotEmpty
          ? RouteName.setupProfileScreen
          : RouteName.dashboardScreen,
    );
  }

  String _authError(dynamic response) {
    if (response is Map) {
      final error =
          response['error'] ??
          response['detail'] ??
          response['non_field_errors'];
      if (error != null) return '$error';
      return response.values
          .expand((value) => value is List ? value : [value])
          .join('\n');
    }
    return 'The server did not return a valid login session.';
  }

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
