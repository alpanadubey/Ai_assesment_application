import 'dart:math';
import 'package:get/get.dart';
import 'otp_controller.dart';
import 'otp_bottomsheet.dart';

class LoginController extends GetxController {
  var name  = ''.obs;
  var email = ''.obs;
  var phone = ''.obs;
  var otpCode = ''.obs;

  // Inline validation errors shown below each field
  final nameError  = ''.obs;
  final emailError = ''.obs;
  final phoneError = ''.obs;

  void sendOtp() {
    final n = name.value.trim();
    final e = email.value.trim();
    final p = phone.value.trim();

    // Clear previous errors
    nameError.value  = '';
    emailError.value = '';
    phoneError.value = '';

    bool valid = true;

    if (n.isEmpty) {
      nameError.value = 'Please enter your full name.';
      valid = false;
    }
    if (!GetUtils.isEmail(e)) {
      emailError.value = 'Please enter a valid email address.';
      valid = false;
    }
    if (p.length != 10 || !GetUtils.isNumericOnly(p)) {
      phoneError.value = 'Mobile number must be exactly 10 digits.';
      valid = false;
    }

    if (!valid) return;

    otpCode.value = (1000 + Random().nextInt(9000)).toString();
    print('Generated OTP → ${otpCode.value}');

    if (Get.isRegistered<OtpController>()) {
      Get.delete<OtpController>();
    }
    Get.put(OtpController());

    Get.bottomSheet(
      OtpBottomSheet(),
      isScrollControlled: true,
    );
  }
}
