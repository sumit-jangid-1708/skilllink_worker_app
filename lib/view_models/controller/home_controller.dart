import 'package:get/get.dart';

import '../../models/service_request_model.dart';
import '../../models/technician_profile_model.dart';
import '../../utils/utils.dart';
import '../services/home_service.dart';
import 'base_controller.dart';

class HomeController extends GetxController with BaseController {
  final HomeService homeService;

  HomeController({HomeService? service})
    : homeService = service ?? HomeService();

  final dashboard = <String, dynamic>{}.obs;
  final profile = <String, dynamic>{}.obs;
  final incomingRequests = <Map<String, dynamic>>[].obs;
  final activeJobs = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isActionLoading = false.obs;

  TechnicianProfileModel get profileModel => TechnicianProfileModel(profile);

  @override
  void onReady() {
    super.onReady();
    getHomeData();
  }

  Future<void> getHomeData() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final values = await Future.wait([
        homeService.getDashboardApi(),
        homeService.getProfileApi(),
        homeService.getCurrentUserApi(),
      ]);
      dashboard.assignAll(Map<String, dynamic>.from(values[0] as Map));
      final profileData = Map<String, dynamic>.from(values[1] as Map);
      final currentUser = Map<String, dynamic>.from(values[2] as Map);
      profileData['is_active'] = currentUser['is_active'] == true;
      final type = '${profileData['worker_type'] ?? ''}';
      final verification = '${profileData['verification_status'] ?? ''}';
      final canLoadJobs =
          profileData['is_profile_complete'] == true &&
          currentUser['is_active'] == true &&
          (type == 'professional' || type == 'local') &&
          verification == 'verified';

      if (canLoadJobs) {
        final requests = <Future<dynamic>>[homeService.getActiveJobsApi()];
        if (type == 'local') requests.add(homeService.getIncomingRequestsApi());
        final jobResponses = await Future.wait(requests);
        activeJobs.assignAll(
          ServiceRequestModel.listFrom(jobResponses[0])
              .map((job) => job.data)
              .toList(),
        );
        incomingRequests.assignAll(
          type == 'local'
              ? ServiceRequestModel.listFrom(jobResponses[1])
                    .map((job) => job.data)
                    .toList()
              : <Map<String, dynamic>>[],
        );
      } else {
        activeJobs.clear();
        incomingRequests.clear();
      }
      profile.assignAll(profileData);
    } catch (error) {
      handleError(error, onRetry: getHomeData);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> acceptJob(int id) async {
    if (isActionLoading.value ||
        !profileModel.isWorkerTypeClassified ||
        profileModel.workerType != 'local') {
      return;
    }
    await _runOfferAction(id, homeService.acceptJobApi, 'Booking accepted');
  }

  Future<void> rejectJob(int id) async {
    if (isActionLoading.value || profileModel.workerType != 'local') return;
    await _runOfferAction(id, homeService.rejectJobApi, 'Booking rejected');
  }

  Future<void> _runOfferAction(
    int id,
    Future<dynamic> Function(int) action,
    String message,
  ) async {
    isActionLoading.value = true;
    try {
      await action(id);
      Utils.successToast(message);
      await getHomeData();
    } catch (error) {
      handleError(error);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> updateAvailability(bool value) async {
    if (isActionLoading.value) return;
    if (profileModel.workerType != 'local') {
      Utils.errorToast(
        'Only independent local technicians can change availability in the app.',
      );
      return;
    }
    if (value && !profileModel.isEligibleForJobs) {
      Utils.errorToast(
        'Complete your profile and wait for admin verification before going online.',
      );
      return;
    }
    isActionLoading.value = true;
    try {
      final response = await homeService.updateAvailabilityApi(value);
      profile.assignAll(Map<String, dynamic>.from(response as Map));
      Utils.successToast(value ? 'You are online' : 'You are offline');
      await getHomeData();
    } catch (error) {
      handleError(error);
    } finally {
      isActionLoading.value = false;
    }
  }
}
