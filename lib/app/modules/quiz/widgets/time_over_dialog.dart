import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:assesment/app/theme/app_theme.dart';
import '../quiz_controller.dart';

class TimeOverDialog extends StatelessWidget {
  const TimeOverDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final QuizController ctrl = Get.find();

    return WillPopScope(
      onWillPop: () async => false, // disable back button
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [


            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Image.asset(ctrl.iconPath, width: 32, height: 32),
                      const SizedBox(width: 12),
                      // Title
                      Expanded(
                        child: Text(
                          ctrl.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),


                Positioned(
                  bottom: -32,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: const Center(
                      child: Icon(Icons.timer, size: 32, color: Colors.redAccent),
                    ),
                  ),
                ),
              ],
            ),


            const SizedBox(height: 32),


            const Text(
              '00:00',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),


            Text(
              'Your assessment is Over',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),


            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: ctrl.submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Submit Assessments'),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
