class ServiceRequestModel {
  final Map<String, dynamic> data;

  const ServiceRequestModel(this.data);

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) =>
      ServiceRequestModel(Map<String, dynamic>.from(json));

  int get id => int.tryParse('${data['id'] ?? ''}') ?? 0;
  String get requestId => '${data['request_id'] ?? ''}';
  String get status => '${data['status'] ?? ''}';
  String get bookingType => '${data['booking_type'] ?? ''}';
  String get categoryName => '${data['skill_category_name'] ?? 'Service'}';
  String get title => '${data['sub_category'] ?? categoryName}';
  String? get resolutionDueAt => data['resolution_due_at']?.toString();

  static List<ServiceRequestModel> listFrom(dynamic response) {
    final dynamic values = response is Map ? response['results'] : response;
    if (values is! List) return const [];
    return values
        .whereType<Map>()
        .map(
          (item) =>
              ServiceRequestModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}
