import 'package:get/get.dart';
import '../../routes/app_routes.dart';


class Assessment {
  final String title;
  final String iconPath;
  final String brief;

  Assessment({
    required this.title,
    required this.iconPath,
    required this.brief,
  });
}

class HomeController extends GetxController {

  final assessments = <Assessment>[
    Assessment(
      title: 'Flutter Development',
      iconPath: 'assets/icons/flutter.png',
      brief: 'Build beautiful native apps with ease.',
    ),
    Assessment(
      title: 'JavaScript Development',
      iconPath: 'assets/icons/javascript.png',
      brief: 'Master the JavaScript.',
    ),
    Assessment(
      title: 'Python Development',
      iconPath: 'assets/icons/python.png',
      brief: 'Master the Python Development for backend.',
    ),
    Assessment(
      title: 'Java',
      iconPath: 'assets/icons/java.png',
      brief: 'Understand core tech concepts of Java.',
    ),

  ].obs;


  void goToAssessmentDetails(Assessment a) {
    Get.toNamed(
      AppRoutes.ASSESSMENT_DETAILS,
      arguments: {
        'title': a.title,
        'iconPath': a.iconPath,
      },
    );
  }
}
