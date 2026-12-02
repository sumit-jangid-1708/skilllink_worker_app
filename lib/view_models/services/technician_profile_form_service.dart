import '../../data/network/network_api_services.dart';
import '../../res/app_url/app_url.dart';

class TechnicianProfileFormService {
  final NetworkApiServices api;

  TechnicianProfileFormService({NetworkApiServices? apiServices})
    : api = apiServices ?? NetworkApiServices();

  Future<dynamic> getProfile() => api.getApi(AppUrl.technicianProfile);
  Future<dynamic> getCategories() => api.getApi(AppUrl.categories);
  Future<dynamic> updateProfile(Map<String, dynamic> data) =>
      api.patchApi(data, AppUrl.technicianProfile);
  Future<dynamic> uploadDocuments(Map<String, String> files) =>
      api.multipartApi('PATCH', {}, AppUrl.technicianProfile, files);
}
