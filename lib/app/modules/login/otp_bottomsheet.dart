// import 'dart:async';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../theme/app_theme.dart';
// import 'otp_controller.dart';
//
// class OtpBottomSheet extends GetView<OtpController> {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       // Push the sheet up when the keyboard appears
//       padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//       child: FractionallySizedBox(
//         heightFactor: 0.6,
//         child: SingleChildScrollView(
//           // Ensures content scrolls if it overflows
//           child: Container(
//             padding: const EdgeInsets.all(24),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,  // Wrap content vertically
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // drag handle
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 5,
//                     margin: const EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2.5),
//                     ),
//                   ),
//                 ),
//
//                 // Title
//                 Text(
//                   'Verification Code',
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//
//                 // Subtitle with phone number
//                 Obx(() => Text(
//                   'Enter the 4-digit OTP received on +91-${controller.loginCtrl.phone.value}',
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(fontSize: 14),
//                 )),
//                 const SizedBox(height: 16),
//
//                 // 4-digit input fields
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: List.generate(4, (i) {
//                     final obs = [controller.d1, controller.d2, controller.d3, controller.d4][i];
//                     return SizedBox(
//                       width: 60,
//                       height: 60,
//                       child: TextField(
//                         keyboardType: TextInputType.number,
//                         textAlign: TextAlign.center,
//                         maxLength: 1,
//                         decoration: InputDecoration(
//                           counterText: '',
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         onChanged: (v) {
//                           obs.value = v;
//                           if (v.isNotEmpty) FocusScope.of(context).nextFocus();
//                         },
//                       ),
//                     );
//                   }),
//                 ),
//                 const SizedBox(height: 16),
//
//                 // Countdown
//                 Obx(() => Text(
//                   'Code expires in : ${controller.seconds.value} Sec',
//                   textAlign: TextAlign.center,
//                 )),
//                 const SizedBox(height: 8),
//
//                 // Resend link
//                 Center(
//                   child: Text.rich(
//                     TextSpan(
//                       text: "Didn't receive code? ",
//                       style: const TextStyle(color: Colors.black54),
//                       children: [
//                         TextSpan(
//                           text: 'Resend Code',
//                           style: const TextStyle(color: AppTheme.primaryColor),
//                           recognizer: TapGestureRecognizer()
//                             ..onTap = controller.resendOtp,
//                         ),
//                       ],
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//
//                 const SizedBox(height: 24),
//
//                 // Verify button
//                 SizedBox(
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: controller.verifyOtp,
//                     child: const Text('Verify & Proceed'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


// lib/app/modules/login/otp_bottomsheet.dart

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import 'otp_controller.dart';

class OtpBottomSheet extends GetView<OtpController> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // so it sits above any nav bars
      bottom: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // — Drag handle —
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // — Title —
            Text(
              'Verification Code',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),

            // — Subtitle —
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(() => Text(
                'Enter the 4 digit OTP received on your mobile number +91-${controller.loginCtrl.phone.value}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              )),
            ),
            const SizedBox(height: 24),

            // — OTP fields —
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (i) {
                  final obs = [
                    controller.d1,
                    controller.d2,
                    controller.d3,
                    controller.d4
                  ][i];
                  return SizedBox(
                    width: 60,
                    height: 60,
                    child: TextField(
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                        ),
                      ),
                      onChanged: (v) {
                        obs.value = v;
                        if (v.isNotEmpty) FocusScope.of(context).nextFocus();
                      },
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            // — Countdown —
            Obx(() => Text(
              'Code expires in : ${controller.seconds.value} Sec',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            )),
            const SizedBox(height: 8),

            // — Resend link —
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: "Didn't receive code? ",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  children: [
                    TextSpan(
                      text: 'Resend Code',
                      style: TextStyle(fontSize: 14, color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                      recognizer: TapGestureRecognizer()..onTap = controller.resendOtp,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // — Verify & Proceed button —
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: controller.verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: const Text('Verify & Proceed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
