import 'package:get/get.dart';

// Splash
import '../modules/splash/splash_view.dart';
import '../modules/splash/splash_binding.dart';

// Login
import '../modules/login/login_view.dart';
import '../modules/login/login_binding.dart';

// Home
import '../modules/home/home_view.dart';
import '../modules/home/home_binding.dart';

//assesment
import '../modules/assessments/assessments_view.dart';
import '../modules/assessments/assessments_binding.dart';

//assesment details
import '../modules/assessments/assessment_details_view.dart';
import '../modules/assessments/assessment_details_binding.dart';

import '../modules/quiz/quiz_view.dart';
import '../modules/quiz/quiz_binding.dart';

import '../modules/result/result_view.dart';
import '../modules/result/result_binding.dart';

import '../modules/chatbot/chat_screen.dart';
import '../modules/chatbot/chat_binding.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),

    GetPage(
      name: AppRoutes.ASSESSMENTS,
      page: () => AssessmentsView(),
      binding: AssessmentsBinding(),
    ),

    GetPage(
      name: AppRoutes.ASSESSMENT_DETAILS,
      page: () => AssessmentDetailsView(),
      binding: AssessmentDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.QUIZ,
      page: () => QuizView(),
      binding: QuizBinding(),
    ),

    GetPage(
      name: AppRoutes.RESULT,
      page: () => ResultView(),
      binding: ResultBinding(),
    ),
    GetPage(
      name: AppRoutes.CHAT,
      page: () => const ChatScreen(),
      binding: ChatBinding(),
    ),

  ];
}
