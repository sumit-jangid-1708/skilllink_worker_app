import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'technician_profile_form_screen.dart';
import '../../view_models/controller/edit_profile_controller.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => TechnicianProfileFormScreen(
    editing: true,
    controller: Get.put(EditProfileController()),
  );
}
