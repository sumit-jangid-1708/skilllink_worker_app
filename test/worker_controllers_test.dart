import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink_worker/view_models/controller/home_controller.dart';
import 'package:skilllink_worker/view_models/controller/job_details_controller.dart';
import 'package:skilllink_worker/view_models/controller/jobs_controller.dart';
import 'package:skilllink_worker/view_models/services/home_service.dart';
import 'package:skilllink_worker/view_models/services/job_details_service.dart';
import 'package:skilllink_worker/view_models/services/jobs_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('professional dashboard loads assigned jobs and never requests local offers', () async {
    final service = _HomeServiceFake(workerType: 'professional');
    final controller = HomeController(service: service);

    await controller.getHomeData();

    expect(controller.activeJobs, hasLength(1));
    expect(controller.activeJobs.single['status'], 'assigned');
    expect(controller.incomingRequests, isEmpty);
    expect(service.incomingCalls, 0);
  });

  test(
    'local dashboard loads private incoming requests and active jobs',
    () async {
      final service = _HomeServiceFake(workerType: 'local');
      final controller = HomeController(service: service);

      await controller.getHomeData();

      expect(controller.incomingRequests, hasLength(1));
      expect(
        controller.incomingRequests.single['booking_type'],
        'direct_local',
      );
      expect(controller.activeJobs, hasLength(1));
      expect(service.incomingCalls, 1);
    },
  );

  test(
    'job history contains backend completed and cancelled bookings only',
    () async {
      final controller = JobsController(service: _JobsServiceFake());

      await controller.getJobs();

      expect(controller.jobs.map((job) => job['status']).toSet(), {
        'completed',
        'cancelled',
      });
      expect(
        controller.jobs.any((job) => job['status'] == 'pending_acceptance'),
        isFalse,
      );
    },
  );

  test('company assignment has no local accept or reject state', () {
    final controller = JobDetailsController(service: _JobDetailsServiceFake());
    controller.request
      ..clear()
      ..addAll({
      'booking_type': 'company_managed',
      'status': 'assigned',
      });
    expect(controller.isLocalOffer, isFalse);
  });
}

class _HomeServiceFake extends HomeService {
  final String workerType;
  int incomingCalls = 0;

  _HomeServiceFake({required this.workerType});

  @override
  Future<dynamic> getDashboardApi() async => {
    'jobs_today': 2,
    'total_completed': 8,
    'avg_rating': '4.8',
  };

  @override
  Future<dynamic> getProfileApi() async => {
    'full_name': 'Test Worker',
    'worker_type': workerType,
    'verification_status': 'verified',
    'is_profile_complete': true,
    'is_available': true,
  };

  @override
  Future<dynamic> getCurrentUserApi() async => {
    'role': 'technician',
    'is_active': true,
  };

  @override
  Future<dynamic> getActiveJobsApi() async => [
    {
      'id': 4,
      'status': 'assigned',
      'booking_type': workerType == 'local'
          ? 'direct_local'
          : 'company_managed',
    },
  ];

  @override
  Future<dynamic> getIncomingRequestsApi() async {
    incomingCalls++;
    return [
      {'id': 5, 'status': 'pending_acceptance', 'booking_type': 'direct_local'},
    ];
  }
}

class _JobsServiceFake extends JobsService {
  @override
  Future<dynamic> getHistoryApi(String filter) async => [
    {'id': 1, 'status': 'completed', 'completed_at': '2026-11-01T10:00:00Z'},
  ];

  @override
  Future<dynamic> getWorkerRequestsApi() async => [
    {'id': 2, 'status': 'cancelled', 'created_at': '2026-11-02T10:00:00Z'},
    {'id': 3, 'status': 'pending_acceptance'},
  ];
}

class _JobDetailsServiceFake extends JobDetailsService {}
