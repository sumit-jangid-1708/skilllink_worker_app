import '../../data/network/network_api_services.dart';
import '../../res/app_url/app_url.dart';

class JobsService {
  final NetworkApiServices _apiServices;

  JobsService({NetworkApiServices? apiServices})
    : _apiServices = apiServices ?? NetworkApiServices();

  Future<dynamic> getHistoryApi(String filter) async {
    final url = filter.isEmpty
        ? AppUrl.technicianHistory
        : '${AppUrl.technicianHistory}?filter=$filter';
    return await _apiServices.getApi(url);
  }

  Future<dynamic> getWorkerRequestsApi() async =>
      await _apiServices.getApi(AppUrl.technicianRequests);
}
