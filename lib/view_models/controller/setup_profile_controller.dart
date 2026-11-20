import '../services/setup_profile_service.dart';
import 'technician_profile_form_controller.dart';

class SetupProfileController extends TechnicianProfileFormController {
  SetupProfileController() : super(profileService: SetupProfileService());
}
