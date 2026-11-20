import 'package:get/get.dart';

import '../../models/service_request_model.dart';
import '../services/jobs_service.dart';
import 'base_controller.dart';

class JobsController extends GetxController with BaseController {
  final JobsService jobsService;

  JobsController({JobsService? service})
    : jobsService = service ?? JobsService();

  final selectedFilter = 'All'.obs;
  final jobs = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onReady() {
    super.onReady();
    getJobs();
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    getJobs();
  }

  Future<void> getJobs() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final filter = selectedFilter.value == 'This Week'
          ? 'this_week'
          : selectedFilter.value == 'This Month'
          ? 'this_month'
          : '';
      final results = await Future.wait([
        jobsService.getHistoryApi(filter),
        jobsService.getWorkerRequestsApi(),
      ]);
      final history = ServiceRequestModel.listFrom(results[0]);
      final requests = ServiceRequestModel.listFrom(results[1]);
      final merged = <int, Map<String, dynamic>>{};
      for (final job in history) {
        if (job.id > 0 && job.status == 'completed') {
          merged[job.id] = job.data;
        }
      }
      for (final job in requests) {
        if (job.id > 0 && job.status == 'cancelled') {
          merged[job.id] = job.data;
        }
      }
      jobs.assignAll(
        merged.values.toList()..sort((a, b) => _date(b).compareTo(_date(a))),
      );
    } catch (error) {
      handleError(error, onRetry: getJobs);
    } finally {
      isLoading.value = false;
    }
  }

  DateTime _date(Map<String, dynamic> job) =>
      DateTime.tryParse(
        '${job['completed_at'] ?? job['updated_at'] ?? job['created_at'] ?? ''}',
      ) ??
      DateTime.fromMillisecondsSinceEpoch(0);
}
