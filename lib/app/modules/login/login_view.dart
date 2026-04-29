// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../theme/app_theme.dart';
// import 'login_controller.dart';
// import 'otp_bottomsheet.dart';  // import your OTP sheet
//
// class LoginView extends GetView<LoginController> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // If you want an AppBar, add it here; otherwise drop this:
//       appBar: AppBar(
//         title: const Text('APEX UNIVERSITY'),
//         backgroundColor: AppTheme.primaryColor,
//         centerTitle: true,
//
//       ),
//
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//
//               const Text('Virtual Job Fair Registration'),
//               const SizedBox(height: 16),
//
//               // Name
//               const Text('Name'),
//               const SizedBox(height: 8),
//               TextField(
//                 onChanged: (v) => controller.name.value = v.trim(),
//                 decoration: InputDecoration(
//                   hintText: 'Enter your name',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//
//               // Mobile Number
//               const Text('Mobile Number'),
//               const SizedBox(height: 8),
//               TextField(
//                 keyboardType: TextInputType.phone,
//                 onChanged: (v) => controller.phone.value = v.trim(),
//                 decoration: InputDecoration(
//                   hintText: 'Enter your mobile number',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//
//               // Email Address
//               const Text('Email Address'),
//               const SizedBox(height: 8),
//               TextField(
//                 keyboardType: TextInputType.emailAddress,
//                 onChanged: (v) => controller.email.value = v.trim(),
//                 decoration: InputDecoration(
//                   hintText: 'Enter your email address',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 32),
//
//               // Trigger OTP flow
//               SizedBox(
//                 height: 50,
//                 child: ElevatedButton(
//                   onPressed: controller.sendOtp,
//                   child: const Text('Get Started'),
//                 ),
//               ),
//
//               const SizedBox(height: 16),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// lib/app/modules/login/login_view.dart

// lib/app/modules/login/login_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: Colors.grey.shade200,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  Text(
                    'Apex University',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall  // Material 3 equivalent of headline6
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,    // darker for visibility
                    ),
                  ),
                  const SizedBox(height: 8),


                  Text(
                    'Virtual Job Fair Registration Form',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'Name',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() => TextField(
                    onChanged: (v) {
                      controller.name.value = v.trim();
                      if (controller.nameError.value.isNotEmpty) {
                        controller.nameError.value = '';
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Enter your name',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                      errorText: controller.nameError.value.isNotEmpty
                          ? controller.nameError.value
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.primaryColor),
                      ),
                    ),
                  )),
                  const SizedBox(height: 16),


                  Text(
                    'Mobile Number',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() => TextField(
                    keyboardType: TextInputType.phone,
                    onChanged: (v) {
                      controller.phone.value = v.trim();
                      if (controller.phoneError.value.isNotEmpty) {
                        controller.phoneError.value = '';
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Enter your mobile number',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                      errorText: controller.phoneError.value.isNotEmpty
                          ? controller.phoneError.value
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.primaryColor),
                      ),
                    ),
                  )),
                  const SizedBox(height: 16),

                  Text(
                    'Email Address',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() => TextField(
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (v) {
                      controller.email.value = v.trim();
                      if (controller.emailError.value.isNotEmpty) {
                        controller.emailError.value = '';
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Enter your email address',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                      errorText: controller.emailError.value.isNotEmpty
                          ? controller.emailError.value
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.primaryColor),
                      ),
                    ),
                  )),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),


      bottomNavigationBar: Container(
        color: Colors.grey.shade200,   // matches scaffold
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              onPressed: controller.sendOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('Get Started'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

