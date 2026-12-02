class AppUrl {
  static const String baseUrl = "https://skilllink-backend-v85z.onrender.com";
  static const String authBaseUrl = "$baseUrl/api/auth";
  static const String servicesBaseUrl = "$baseUrl/api/services";
  static const String sendOtp = "$authBaseUrl/send-otp/";
  static const String verifyOtp = "$authBaseUrl/verify-otp/";
  static const String register = "$authBaseUrl/register/";
  static const String login = "$authBaseUrl/login/";
  static const String technicianProfile = "$authBaseUrl/profile/technician/";
  static const String me = "$authBaseUrl/me/";
  static final String categories = "$servicesBaseUrl/categories/";
  static final String technicianDashboard =
      "$servicesBaseUrl/technician/dashboard/";
  static final String technicianIncoming =
      "$servicesBaseUrl/technician/incoming/";
  static final String technicianActiveJobs =
      "$servicesBaseUrl/technician/active-jobs/";
  static final String technicianHistory =
      "$servicesBaseUrl/technician/history/";
  static final String technicianRequests = "$servicesBaseUrl/requests/";
  static String requestDetail(int id) => "$servicesBaseUrl/requests/$id/";
  static String acceptJob(int id) => "$servicesBaseUrl/requests/$id/accept/";
  static String rejectJob(int id) => "$servicesBaseUrl/requests/$id/reject/";
  static String contactCustomer(int id) =>
      "$servicesBaseUrl/requests/$id/contacted/";
  static String onTheWay(int id) => "$servicesBaseUrl/requests/$id/on-the-way/";
  static String arrived(int id) => "$servicesBaseUrl/requests/$id/arrived/";
  static String verifyStartOtp(int id) =>
      "$servicesBaseUrl/requests/$id/start/";
  static String completeWork(int id) =>
      "$servicesBaseUrl/requests/$id/complete-work/";
  static String uploadJobPhotos(int id) =>
      "$servicesBaseUrl/requests/$id/photos/";
  static String mediaUrl(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    final uri = Uri.tryParse(value.trim());
    if (uri == null) return '';
    final base = Uri.parse(baseUrl);
    if (uri.hasScheme) {
      return uri.host == base.host
          ? uri.replace(scheme: base.scheme).toString()
          : uri.toString();
    }
    return base
        .replace(path: '/', query: null, fragment: null)
        .resolveUri(uri)
        .toString();
  }
}
