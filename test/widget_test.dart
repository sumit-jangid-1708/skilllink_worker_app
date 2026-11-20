import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink_worker/models/service_request_model.dart';
import 'package:skilllink_worker/models/technician_profile_model.dart';
import 'package:skilllink_worker/res/app_url/app_url.dart';

void main() {
  test('backend request payloads parse paginated and list responses', () {
    final jobs = ServiceRequestModel.listFrom({
      'count': 1,
      'results': [
        {
          'id': 12,
          'request_id': 'SL-20261129-abc',
          'status': 'assigned',
          'booking_type': 'company_managed',
          'skill_category_name': 'Electrical',
          'resolution_due_at': '2026-12-01T12:00:00Z',
        },
      ],
    });

    expect(jobs, hasLength(1));
    expect(jobs.single.id, 12);
    expect(jobs.single.bookingType, 'company_managed');
    expect(jobs.single.resolutionDueAt, '2026-12-01T12:00:00Z');
  });

  test('worker eligibility reflects backend controlled fields', () {
    final completeProfessional = TechnicianProfileModel({
      'is_active': true,
      'worker_type': 'professional',
      'verification_status': 'verified',
      'is_profile_complete': true,
      'is_available': true,
    });
    final unclassified = TechnicianProfileModel({
      'is_active': true,
      'worker_type': '',
      'verification_status': 'pending',
      'is_profile_complete': false,
    });

    expect(completeProfessional.canReceiveJobs, isTrue);
    expect(unclassified.isWorkerTypeClassified, isFalse);
    expect(unclassified.canReceiveJobs, isFalse);
    expect(unclassified.missingEditableFields, isNotEmpty);
  });

  test('worker app endpoint URLs match current Django routes', () {
    expect(
      AppUrl.technicianActiveJobs,
      endsWith('/api/services/technician/active-jobs/'),
    );
    expect(
      AppUrl.technicianIncoming,
      endsWith('/api/services/technician/incoming/'),
    );
    expect(
      AppUrl.contactCustomer(12),
      endsWith('/api/services/requests/12/contacted/'),
    );
    expect(
      AppUrl.onTheWay(12),
      endsWith('/api/services/requests/12/on-the-way/'),
    );
    expect(AppUrl.arrived(12), endsWith('/api/services/requests/12/arrived/'));
    expect(
      AppUrl.verifyStartOtp(12),
      endsWith('/api/services/requests/12/start/'),
    );
    expect(
      AppUrl.completeWork(12),
      endsWith('/api/services/requests/12/complete-work/'),
    );
  });
}
