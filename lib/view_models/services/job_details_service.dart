import '../../data/network/network_api_services.dart';
import '../../res/app_url/app_url.dart';

class JobDetailsService {
  final NetworkApiServices _apiServices;

  JobDetailsService({NetworkApiServices? apiServices})
    : _apiServices = apiServices ?? NetworkApiServices();

  Future<dynamic> getRequestApi(int id) async =>
      await _apiServices.getApi(AppUrl.requestDetail(id));

  Future<dynamic> acceptJobApi(int id) async =>
      await _apiServices.postApi({}, AppUrl.acceptJob(id), requiresAuth: true);

  Future<dynamic> rejectJobApi(int id) async =>
      await _apiServices.postApi({}, AppUrl.rejectJob(id), requiresAuth: true);

  Future<dynamic> contactCustomerApi(int id) async => await _apiServices
      .postApi({}, AppUrl.contactCustomer(id), requiresAuth: true);

  Future<dynamic> onTheWayApi(int id) async =>
      await _apiServices.postApi({}, AppUrl.onTheWay(id), requiresAuth: true);

  Future<dynamic> arrivedApi(int id) async =>
      await _apiServices.postApi({}, AppUrl.arrived(id), requiresAuth: true);

  Future<dynamic> verifyStartOtpApi(int id, String otp) async =>
      await _apiServices.postApi(
        {'otp': otp},
        AppUrl.verifyStartOtp(id),
        requiresAuth: true,
      );

  Future<dynamic> completeWorkApi(
    int id,
    String remarks, {
    String? evidencePath,
  }) async => await _apiServices.multipartApi(
    'POST',
    {'remarks': remarks},
    AppUrl.completeWork(id),
    evidencePath == null ? {} : {'photo_after': evidencePath},
  );

  Future<dynamic> uploadPhotosApi(int id, Map<String, String> files) async =>
      await _apiServices.multipartApi(
        'PATCH',
        {},
        AppUrl.uploadJobPhotos(id),
        files,
      );
}
