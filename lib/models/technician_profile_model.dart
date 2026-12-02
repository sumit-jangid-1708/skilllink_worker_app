class TechnicianProfileModel {
  final Map<String, dynamic> data;

  const TechnicianProfileModel(this.data);

  factory TechnicianProfileModel.fromJson(Map<String, dynamic> json) =>
      TechnicianProfileModel(Map<String, dynamic>.from(json));

  String get workerType => '${data['worker_type'] ?? ''}';
  String get verificationStatus =>
      '${data['verification_status'] ?? 'pending'}';
  bool get isProfileComplete => data['is_profile_complete'] == true;
  bool get isAvailable => data['is_available'] == true;
  bool get isActive => data['is_active'] != false;
  String get fullName => '${data['full_name'] ?? ''}';
  double get rating => double.tryParse('${data['avg_rating'] ?? 0}') ?? 0;
  int get totalReviews => int.tryParse('${data['total_reviews'] ?? 0}') ?? 0;

  bool get isWorkerTypeClassified =>
      workerType == 'professional' || workerType == 'local';
  bool get isEligibleForJobs =>
      isActive &&
      isWorkerTypeClassified &&
      verificationStatus == 'verified' &&
      isProfileComplete;
  bool get canReceiveJobs => isEligibleForJobs && isAvailable;

  List<String> get missingEditableFields {
    final missing = <String>[];
    for (final entry in <String, String>{
      'full_name': 'Full name',
      'email': 'Email',
      'address': 'Address',
      'city': 'City',
      'state': 'State',
      'pincode': 'PIN code',
      'id_proof_type': 'ID proof type',
      'hourly_rate': 'Hourly rate',
    }.entries) {
      if ('${data[entry.key] ?? ''}'.trim().isEmpty) {
        missing.add(entry.value);
      }
    }
    if (!RegExp(r'^\d{6}$').hasMatch('${data['pincode'] ?? ''}')) {
      missing.remove('PIN code');
      missing.add('6-digit PIN code');
    }
    if ('${data['profile_photo'] ?? ''}'.trim().isEmpty) {
      missing.add('Profile photo');
    }
    if ('${data['id_proof'] ?? ''}'.trim().isEmpty) {
      missing.add('Identity proof image');
    }
    final skills = data['skill_categories'];
    if (skills is! List || skills.isEmpty) {
      missing.add('At least one skill');
    }
    return missing;
  }
}
