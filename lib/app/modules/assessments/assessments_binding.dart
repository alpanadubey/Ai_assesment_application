import 'package:get/get.dart';
import 'assessments_controller.dart';

class AssessmentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AssessmentsController());
  }
}
