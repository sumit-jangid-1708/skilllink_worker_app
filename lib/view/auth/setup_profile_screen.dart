import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../profile/technician_profile_form_screen.dart';
import '../../view_models/controller/setup_profile_controller.dart';

class SetupProfileScreen extends StatelessWidget {
  const SetupProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => TechnicianProfileFormScreen(
    editing: false,
    controller: Get.put(SetupProfileController()),
  );
}
