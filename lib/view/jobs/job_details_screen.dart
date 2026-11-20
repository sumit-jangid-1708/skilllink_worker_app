import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../res/app_url/app_url.dart';
import '../../res/colors/app_colors.dart';
import '../../view_models/controller/job_details_controller.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(JobDetailsController());
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColor.background,
      body: Obx(() {
        final job = controller.request;
        if (controller.isLoading.value && job.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (job.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Booking details are unavailable.'),
                TextButton(
                  onPressed: controller.getRequest,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        final status = controller.status;
        final category = '${job['skill_category_name'] ?? 'Service'}';
        final imageUrl = AppUrl.mediaUrl(job['image']?.toString());
        final professional = controller.bookingType == 'company_managed';
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.getRequest,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF1B51E5),
                            Color(0xFF2563EB),
                            Color(0xFF3B82F6),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(32),
                        ),
                      ),
                      padding: EdgeInsets.only(
                        top: topPadding + 12,
                        left: 16,
                        right: 16,
                        bottom: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: Get.back,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Booking Details',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${job['sub_category'] ?? category}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$category · ${job['urgency'] ?? 'normal'}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          Text(
                            '${job['request_id'] ?? ''} · ${_label(status)}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('JOB STATUS'),
                          const SizedBox(height: 8),
                          _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _statusMessage(status),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (professional &&
                                    job['resolution_due_at'] != null) ...[
                                  const SizedBox(height: 8),
                                  _slaText(job['resolution_due_at'].toString()),
                                ],
                                if (job['contacted_at'] != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Customer contact logged: ${job['contacted_at']}',
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('REQUEST'),
                          const SizedBox(height: 8),
                          _card(
                            child: Text(
                              '${job['description'] ?? 'No description'}',
                            ),
                          ),
                          const SizedBox(height: 18),
                          _sectionTitle('LOCATION'),
                          const SizedBox(height: 8),
                          _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${job['address'] ?? 'Address unavailable'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('${job['city'] ?? ''}'),
                                if (job['scheduled_at'] != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Scheduled: ${job['scheduled_at']}'
                                        .replaceFirst('T', ' '),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (status == 'assigned' ||
                              status == 'on_the_way' ||
                              status == 'arrived') ...[
                            const SizedBox(height: 18),
                            _card(
                              child: const Text(
                                'Customer phone details are not included in the current backend booking response. Contact logging is available after contacting the customer through an approved channel.',
                              ),
                            ),
                          ],
                          if (imageUrl.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            _sectionTitle('CUSTOMER PHOTO'),
                            const SizedBox(height: 8),
                            _card(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  imageUrl,
                                  height: 170,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ],
                          if (job['photo_after'] != null) ...[
                            const SizedBox(height: 18),
                            _sectionTitle('WORK EVIDENCE'),
                            const SizedBox(height: 8),
                            _imageCard(
                              AppUrl.mediaUrl(job['photo_after'].toString()),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _actionPanel(context, controller, status),
          ],
        );
      }),
    );
  }

  Widget _actionPanel(
    BuildContext context,
    JobDetailsController controller,
    String status,
  ) {
    if (status == 'pending_acceptance' &&
        controller.bookingType == 'direct_local') {
      return _bottomBar(context, [
        OutlinedButton(
          onPressed: controller.isActionLoading.value
              ? null
              : controller.rejectJob,
          child: const Text('Reject'),
        ),
        ElevatedButton(
          onPressed: controller.isActionLoading.value
              ? null
              : controller.acceptJob,
          child: const Text('Accept booking'),
        ),
      ]);
    }
    if (status == 'assigned') {
      return _bottomBar(context, [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: controller.isActionLoading.value
                ? null
                : controller.recordCustomerContact,
            icon: const Icon(Icons.phone_outlined),
            label: const Text('Contacted'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: controller.isActionLoading.value
                ? null
                : controller.onTheWay,
            child: const Text('On the Way'),
          ),
        ),
      ]);
    }
    if (status == 'on_the_way') {
      return _bottomBar(context, [
        Expanded(
          child: ElevatedButton(
            onPressed: controller.isActionLoading.value
                ? null
                : controller.arrived,
            child: const Text('Mark Arrived'),
          ),
        ),
      ]);
    }
    if (status == 'arrived') {
      return _bottomBar(context, [
        Expanded(
          child: TextField(
            controller: controller.otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Customer start OTP',
              counterText: '',
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: controller.isActionLoading.value
              ? null
              : controller.verifyOtp,
          child: controller.isActionLoading.value
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(),
                )
              : const Text('Verify'),
        ),
      ]);
    }
    if (status == 'in_progress') {
      return Container(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          MediaQuery.of(context).padding.bottom + 10,
        ),
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.remarksController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Completion remarks',
                hintText: 'Describe the work completed',
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: controller.isActionLoading.value
                      ? null
                      : () => _pickEvidence(controller),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    controller.evidencePath.value.isEmpty
                        ? 'Add evidence (optional)'
                        : 'Evidence selected',
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: controller.isActionLoading.value
                      ? null
                      : controller.completeWork,
                  child: controller.isActionLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(),
                        )
                      : const Text('Submit Work Done'),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _pickEvidence(JobDetailsController controller) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    controller.setEvidence(image?.path);
  }

  Widget _bottomBar(BuildContext context, List<Widget> actions) => Container(
    padding: EdgeInsets.fromLTRB(
      16,
      12,
      16,
      MediaQuery.of(context).padding.bottom + 12,
    ),
    color: Colors.white,
    child: Row(
      children: actions
          .map(
            (action) => action is Expanded ? action : Expanded(child: action),
          )
          .toList(),
    ),
  );

  Widget _imageCard(String url) => _card(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        url,
        height: 170,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image_outlined),
      ),
    ),
  );

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: AppColor.textSecondary,
      letterSpacing: 0.8,
    ),
  );

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColor.cardBackground,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColor.grey200.withValues(alpha: 0.6)),
    ),
    child: child,
  );

  Widget _slaText(String value) {
    final due = DateTime.tryParse(value)?.toLocal();
    if (due == null) return const SizedBox.shrink();
    final remaining = due.difference(DateTime.now());
    if (remaining.isNegative) {
      return const Text(
        '48-hour SLA overdue',
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      );
    }
    return Text(
      'SLA due ${due.toString().substring(0, 16)} · ${remaining.inHours}h ${remaining.inMinutes.remainder(60)}m left',
      style: const TextStyle(
        color: AppColor.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _statusMessage(String status) => switch (status) {
    'work_done' => 'Work submitted. Waiting for customer confirmation.',
    'completed' => 'Customer confirmed this booking as completed.',
    'disputed' => 'This booking is disputed and awaiting admin review.',
    'cancelled' => 'This booking was cancelled by the customer.',
    'arrived' => 'Ask the customer for the start OTP before beginning work.',
    'in_progress' => 'Work is in progress. Submit remarks when finished.',
    _ => 'Current status: ${_label(status)}',
  };

  String _label(String value) => value.replaceAll('_', ' ').toUpperCase();
}
