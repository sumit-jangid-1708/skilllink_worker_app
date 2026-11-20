import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/technician_profile_model.dart';
import '../../res/colors/app_colors.dart';
import '../../res/components/widgets/home_header.dart';
import '../../res/components/widgets/request_card.dart';
import '../../res/components/widgets/stat_card.dart';
import '../../res/routes/routes_names.dart';
import '../../view_models/controller/home_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    return Scaffold(
      backgroundColor: AppColor.background,
      body: Obx(() {
        final profile = TechnicianProfileModel(controller.profile);
        final stats = controller.dashboard;
        final professional = profile.workerType == 'professional';
        return RefreshIndicator(
          onRefresh: controller.getHomeData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              HomeHeader(
                userName: profile.fullName.isEmpty
                    ? 'Technician'
                    : profile.fullName,
                userRole: _workerLabel(profile.workerType),
                isVerified: profile.verificationStatus == 'verified',
                notificationCount: 0,
                initialOnlineStatus: profile.isAvailable,
                onOnlineStatusChanged: profile.canReceiveJobs
                    ? controller.updateAvailability
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.isLoading.value &&
                        controller.profile.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (!profile.isActive)
                      _statusPanel(
                        title: 'Account inactive',
                        message: 'Contact SkillLink support to restore account access.',
                      )
                    else if (profile.missingEditableFields.isNotEmpty)
                      _statusPanel(
                        title: 'Complete your profile',
                        message:
                            'Required: ${profile.missingEditableFields.join(', ')}',
                        buttonText: 'Complete Profile',
                        onTap: () => Get.toNamed(RouteName.setupProfileScreen),
                      )
                    else if (!profile.isWorkerTypeClassified)
                      _statusPanel(
                        title: 'Worker type pending',
                        message: 'SkillLink Admin must classify your account before you can receive jobs.',
                      )
                    else if (profile.verificationStatus != 'verified')
                      _statusPanel(
                        title: profile.verificationStatus == 'rejected'
                            ? 'Profile needs review'
                            : 'Verification pending',
                        message: 'Your profile is saved. Job access will open after admin verification.',
                        buttonText: 'Review Profile',
                        onTap: () => Get.toNamed(RouteName.editProfileScreen),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Jobs Today',
                            value: '${stats['jobs_today'] ?? 0}',
                            icon: Icons.business_center_rounded,
                            iconBgColor: AppColor.primary.withValues(
                              alpha: 0.12,
                            ),
                            iconColor: AppColor.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Completed',
                            value: '${stats['total_completed'] ?? 0}',
                            icon: Icons.check_circle_rounded,
                            iconBgColor: AppColor.success.withValues(
                              alpha: 0.12,
                            ),
                            iconColor: AppColor.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Rating',
                            value: '${stats['avg_rating'] ?? 0}',
                            icon: Icons.star_rounded,
                            iconBgColor: AppColor.warning.withValues(
                              alpha: 0.15,
                            ),
                            iconColor: AppColor.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      professional ? 'Assigned Jobs' : 'Active Jobs',
                      style: _sectionStyle,
                    ),
                    const SizedBox(height: 12),
                    if (controller.isLoading.value &&
                        controller.activeJobs.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (controller.activeJobs.isEmpty)
                      _emptyMessage('No active jobs right now.')
                    else
                      ...controller.activeJobs.map(
                        (job) => _activeJobCard(context, job, professional),
                      ),
                    if (!professional && profile.workerType == 'local') ...[
                      const SizedBox(height: 24),
                      Text('Incoming Requests', style: _sectionStyle),
                      const SizedBox(height: 12),
                      if (controller.isLoading.value &&
                          controller.incomingRequests.isEmpty)
                        const Center(child: CircularProgressIndicator())
                      else if (controller.incomingRequests.isEmpty)
                        _emptyMessage('No incoming requests.')
                      else
                        ...controller.incomingRequests.map((job) {
                          final id = int.tryParse('${job['id']}') ?? 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: RequestCard(
                              title:
                                  (job['sub_category'] ??
                                          job['skill_category_name'] ??
                                          'Service request')
                                      .toString(),
                              category:
                                  (job['skill_category_name'] ?? 'Service')
                                      .toString(),
                              location:
                                  '${job['city'] ?? ''} · ${job['address'] ?? ''}',
                              distance: (job['urgency'] ?? '').toString(),
                              description: (job['description'] ?? '')
                                  .toString(),
                              badgeText: 'Incoming',
                              onAccept:
                                  id == 0 || controller.isActionLoading.value
                                  ? null
                                  : () => controller.acceptJob(id),
                              onReject:
                                  id == 0 || controller.isActionLoading.value
                                  ? null
                                  : () => controller.rejectJob(id),
                              onDetails: id == 0
                                  ? null
                                  : () => _openJob(controller, id, job),
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  static TextStyle get _sectionStyle => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColor.textPrimary,
  );

  static Widget _activeJobCard(
    BuildContext context,
    Map<String, dynamic> job,
    bool professional,
  ) {
    final status = '${job['status'] ?? ''}';
    final id = int.tryParse('${job['id'] ?? ''}') ?? 0;
    final due = DateTime.tryParse('${job['resolution_due_at'] ?? ''}')
        ?.toLocal();
    final remaining = due?.difference(DateTime.now());
    final overdue = remaining != null && remaining.isNegative;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEAF0FF),
          child: Icon(Icons.handyman_outlined, color: AppColor.primary),
        ),
        title: Text(
          '${job['sub_category'] ?? job['skill_category_name'] ?? 'Service request'}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${job['city'] ?? ''} · $status'),
            if (professional && due != null)
              Text(
                overdue
                    ? '48-hour SLA overdue'
                    : 'SLA due ${due.toString().substring(0, 16)} · ${remaining!.inHours}h ${remaining.inMinutes.remainder(60)}m left',
                style: TextStyle(
                  color: overdue ? Colors.red : AppColor.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (status == 'work_done')
              const Text('Waiting for customer confirmation'),
            if (status == 'disputed')
              const Text('Customer complaint is under review'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: id == 0
            ? null
            : () => _openJob(Get.find<HomeController>(), id, job),
      ),
    );
  }

  static Future<void> _openJob(
    HomeController controller,
    int id,
    Map<String, dynamic> job,
  ) async {
    await Get.toNamed(
      RouteName.jobDetailsScreen,
      arguments: {'id': id, 'request': job},
    );
    await controller.getHomeData();
  }

  static Widget _statusPanel({
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onTap,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF0FF),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Text(message),
        if (buttonText != null && onTap != null)
          TextButton(onPressed: onTap, child: Text(buttonText)),
      ],
    ),
  );

  static Widget _emptyMessage(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Center(
      child: Text(
        message,
        style: const TextStyle(color: AppColor.textSecondary),
      ),
    ),
  );

  static String _workerLabel(String type) => switch (type) {
    'professional' => 'SkillLink Professional',
    'local' => 'Independent Technician',
    _ => 'Worker type pending',
  };
}
