import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_routes.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/services/gemini_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(GeminiService(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,


      initialRoute: AppRoutes.SPLASH,
      getPages: AppPages.pages,
      theme: AppTheme.light,
    );
  }
}
