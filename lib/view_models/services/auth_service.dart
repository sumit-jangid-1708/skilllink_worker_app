import '../../data/network/network_api_services.dart';
import '../../res/app_url/app_url.dart';

class AuthService {
  final NetworkApiServices _apiServices;

  AuthService({NetworkApiServices? apiServices})
    : _apiServices = apiServices ?? NetworkApiServices();

  Future<dynamic> sendOtpApi(Map<String, dynamic> data) async {
    dynamic response = await _apiServices.postApi(data, AppUrl.sendOtp);
    return response;
  }

  Future<dynamic> verifyOtpApi(Map<String, dynamic> data) async {
    dynamic response = await _apiServices.postApi(data, AppUrl.verifyOtp);
    return response;
  }

  Future<dynamic> registerApi(Map<String, dynamic> data) async =>
      _apiServices.postApi(data, AppUrl.register);

  Future<dynamic> loginApi(Map<String, dynamic> data) async =>
      _apiServices.postApi(data, AppUrl.login);

  Future<dynamic> getTechnicianProfileApi() async {
    return await _apiServices.getApi(AppUrl.technicianProfile);
  }

  Future<dynamic> getCurrentUserApi() async =>
      await _apiServices.getApi(AppUrl.me);
}
