import 'package:get/get.dart';

import '../../utils/utils.dart';
import '../../res/routes/routes_names.dart';
import '../services/technician_profile_form_service.dart';
import 'base_controller.dart';

class TechnicianProfileFormController extends GetxController
    with BaseController {
  final TechnicianProfileFormService service;

  TechnicianProfileFormController({
    TechnicianProfileFormService? profileService,
  }) : service = profileService ?? TechnicianProfileFormService();

  final profile = <String, dynamic>{}.obs;
  final categories = <Map<String, dynamic>>[].obs;
  final selectedCategoryIds = <int>[].obs;
  final idProofType = ''.obs;
  final profilePhotoPath = ''.obs;
  final idProofPath = ''.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  Future<void> load() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final values = await Future.wait([
        service.getProfile(),
        service.getCategories(),
      ]);
      profile.assignAll(Map<String, dynamic>.from(values[0] as Map));
      categories.assignAll(_mapList(values[1]));
      selectedCategoryIds.assignAll(_ids(profile['skill_categories']));
      idProofType.value = '${profile['id_proof_type'] ?? ''}';
    } catch (error) {
      handleError(error, onRetry: load);
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSkill(int id) {
    if (id <= 0) return;
    if (selectedCategoryIds.contains(id)) {
      selectedCategoryIds.remove(id);
    } else {
      selectedCategoryIds.add(id);
    }
  }

  Future<void> saveProfile({
    required Map<String, dynamic> data,
    required String photoPath,
    required String proofPath,
  }) async {
    if (isSaving.value) return;
    if (selectedCategoryIds.isEmpty) {
      Utils.errorToast('Select at least one skill.');
      return;
    }
    if (idProofType.value.isEmpty) {
      Utils.errorToast('Select an ID proof type.');
      return;
    }
    if (photoPath.isEmpty && '${profile['profile_photo'] ?? ''}'.isEmpty) {
      Utils.errorToast('Choose a profile photo.');
      return;
    }
    if (proofPath.isEmpty && '${profile['id_proof'] ?? ''}'.isEmpty) {
      Utils.errorToast('Choose an identity proof image.');
      return;
    }
    isSaving.value = true;
    try {
      data['skill_categories'] = selectedCategoryIds.toList();
      data['id_proof_type'] = idProofType.value;
      final updated = await service.updateProfile(data);
      if (updated is Map) profile.assignAll(Map<String, dynamic>.from(updated));

      final files = <String, String>{};
      if (photoPath.isNotEmpty) files['profile_photo'] = photoPath;
      if (proofPath.isNotEmpty) files['id_proof'] = proofPath;
      if (files.isNotEmpty) {
        final withImages = await service.uploadDocuments(files);
        if (withImages is Map) {
          profile.assignAll(Map<String, dynamic>.from(withImages));
        }
      }
      Utils.successToast(
        'Profile saved. SkillLink Admin controls worker classification and verification.',
      );
      Get.offAllNamed(RouteName.dashboardScreen);
    } catch (error) {
      handleError(error);
    } finally {
      isSaving.value = false;
    }
  }

  List<Map<String, dynamic>> _mapList(dynamic response) {
    final values = response is Map ? response['results'] : response;
    if (values is! List) return [];
    return values
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  List<int> _ids(dynamic values) {
    if (values is! List) return [];
    return values
        .map((value) => value is Map ? value['id'] : value)
        .map((value) => int.tryParse('$value') ?? -1)
        .where((id) => id > 0)
        .toList();
  }
}
