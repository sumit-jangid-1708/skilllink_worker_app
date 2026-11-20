import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/utils.dart';
import '../services/job_details_service.dart';
import 'base_controller.dart';
import 'home_controller.dart';

class JobDetailsController extends GetxController with BaseController {
  final JobDetailsService jobDetailsService;

  JobDetailsController({JobDetailsService? service})
    : jobDetailsService = service ?? JobDetailsService();

  final request = <String, dynamic>{}.obs;
  final isLoading = false.obs;
  final isActionLoading = false.obs;
  final evidencePath = ''.obs;
  final otpController = TextEditingController();
  final remarksController = TextEditingController();
  int requestId = 0;

  String get status => '${request['status'] ?? ''}';
  String get bookingType => '${request['booking_type'] ?? ''}';
  bool get isLocalOffer =>
      bookingType == 'direct_local' && status == 'pending_acceptance';

  @override
  void onReady() {
    super.onReady();
    final arguments = Get.arguments;
    if (arguments is Map) {
      requestId =
          int.tryParse('${arguments['id'] ?? arguments['request_id'] ?? ''}') ??
          0;
      if (arguments['request'] is Map) {
        request.assignAll(
          Map<String, dynamic>.from(arguments['request'] as Map),
        );
      }
    }
    if (requestId > 0) getRequest();
  }

  @override
  void onClose() {
    otpController.dispose();
    remarksController.dispose();
    super.onClose();
  }

  Future<void> getRequest() async {
    if (requestId <= 0 || isLoading.value) return;
    isLoading.value = true;
    try {
      final response = await jobDetailsService.getRequestApi(requestId);
      if (response is Map) {
        request.assignAll(Map<String, dynamic>.from(response));
      }
    } catch (error) {
      handleError(error, onRetry: getRequest);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> acceptJob() async {
    if (!isLocalOffer || isActionLoading.value) return;
    await _runAction(
      () => jobDetailsService.acceptJobApi(requestId),
      'Booking accepted',
    );
  }

  Future<void> rejectJob() async {
    if (!isLocalOffer || isActionLoading.value) return;
    await _runAction(
      () => jobDetailsService.rejectJobApi(requestId),
      'Booking rejected',
      popOnSuccess: true,
    );
  }

  Future<void> recordCustomerContact() async => _runAction(
    () => jobDetailsService.contactCustomerApi(requestId),
    'Customer contact recorded',
  );

  Future<void> onTheWay() async => _runAction(
    () => jobDetailsService.onTheWayApi(requestId),
    'Status updated: on the way',
  );

  Future<void> arrived() async => _runAction(
    () => jobDetailsService.arrivedApi(requestId),
    'Arrival recorded',
  );

  Future<void> verifyOtp() async {
    final code = otpController.text.trim();
    if (code.length != 6 || int.tryParse(code) == null) {
      Utils.errorToast('Enter the 6-digit code provided by the customer.');
      return;
    }
    await _runAction(
      () => jobDetailsService.verifyStartOtpApi(requestId, code),
      'Start code verified',
    );
    if (status == 'in_progress') otpController.clear();
  }

  Future<void> completeWork() async {
    final remarks = remarksController.text.trim();
    if (remarks.isEmpty) {
      Utils.errorToast('Add completion remarks before submitting work.');
      return;
    }
    if (status != 'in_progress' || isActionLoading.value) return;
    await _runAction(
      () => jobDetailsService.completeWorkApi(
        requestId,
        remarks,
        evidencePath: evidencePath.value.isEmpty ? null : evidencePath.value,
      ),
      'Work submitted for customer confirmation',
    );
  }

  void setEvidence(String? path) {
    if (path != null) evidencePath.value = path;
  }

  Future<void> _runAction(
    Future<dynamic> Function() action,
    String message, {
    bool popOnSuccess = false,
  }) async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final response = await action();
      if (response is Map && response.containsKey('id')) {
        request.assignAll(Map<String, dynamic>.from(response));
      } else if (popOnSuccess) {
        Get.back();
      } else {
        await _fetchRequestWithoutDialog();
      }
      Utils.successToast(message);
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().getHomeData();
      }
    } catch (error) {
      handleError(error);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> _fetchRequestWithoutDialog() async {
    final response = await jobDetailsService.getRequestApi(requestId);
    if (response is Map) request.assignAll(Map<String, dynamic>.from(response));
  }
}
