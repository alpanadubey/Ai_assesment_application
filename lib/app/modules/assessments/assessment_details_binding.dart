import 'package:get/get.dart';
import 'assessment_details_controller.dart';

class AssessmentDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AssessmentDetailsController());
  }
}
