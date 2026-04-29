import 'package:get/get.dart';
import '../../routes/app_routes.dart';

class AssessmentDetailsController extends GetxController {
  late final String title;
  late final String iconPath;


  final int questions = 20;
  final int marks = 50;
  final int duration = 10; // in minutes

  final String description =
      'Personally passionate and up to date with current trends and technologies, committed to quality and comfortable working';

  final selectedDifficulty = 'medium'.obs;
  final difficulties = ['easy', 'medium', 'hard'];

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>;
    title = args['title'] ?? '';
    iconPath = args['iconPath'] ?? '';
  }

  void setDifficulty(String level) => selectedDifficulty.value = level;

  void startTest() {
    Get.toNamed(
      AppRoutes.QUIZ,
      arguments: {
        'title': title,
        'iconPath': iconPath,
        'difficulty': selectedDifficulty.value,
      },
    );
  }
}
