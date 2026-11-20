import '../services/edit_profile_service.dart';
import 'technician_profile_form_controller.dart';

class EditProfileController extends TechnicianProfileFormController {
  EditProfileController() : super(profileService: EditProfileService());
}
