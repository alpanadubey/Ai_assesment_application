import 'package:get/get.dart';
import '../../routes/app_routes.dart';


class Assessment {
  final String title;
  final String iconPath;  // path to your asset icon
  Assessment(this.title, this.iconPath);
}

class AssessmentsController extends GetxController {

  final assessments = <Assessment>[
    Assessment('Flutter App Development',   'assets/icons/flutter.png'),
    Assessment('Java Development',          'assets/icons/java.png'),
    Assessment('Javascript',                'assets/icons/javascript.png'),
    Assessment('PHP Development',           'assets/icons/php.png'),
    Assessment('React JS Development',      'assets/icons/react.png'),
    Assessment('Node JS Development',       'assets/icons/node.png'),
    Assessment('Angular JS',                'assets/icons/angular.png'),
    Assessment('Python Development',        'assets/icons/python.png'),
    Assessment('Laravel Development',       'assets/icons/laravel.png'),

  ].obs;


  final selectedIndex = (-1).obs;


  void select(int index) {
    selectedIndex.value = index;
  }


  void proceed() {
    if (selectedIndex.value < 0) {
      Get.snackbar('Error', 'Please select an assessment');
      return;
    }
    final item = assessments[selectedIndex.value];


    Get.toNamed(
      AppRoutes.ASSESSMENT_DETAILS,
      arguments: {
        'title': item.title,
        'iconPath': item.iconPath,
      },
    );
  }
}
