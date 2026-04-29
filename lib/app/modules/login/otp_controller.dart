// lib/app/modules/login/otp_controller.dart
import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import 'login_controller.dart';

class OtpController extends GetxController {

  final loginCtrl = Get.find<LoginController>();

  // each digit, plus a countdown
  var d1 = ''.obs, d2 = ''.obs, d3 = ''.obs, d4 = ''.obs;
  var seconds = 60.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _startCountdown();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _startCountdown() {
    seconds.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds.value == 0) {
        t.cancel();
      } else {
        seconds.value--;
      }
    });
  }


  void resendOtp() {
    loginCtrl.otpCode.value = (1000 + Random().nextInt(9000)).toString();
    print('Resent OTP → ${loginCtrl.otpCode.value}');
    _startCountdown();
  }


  void verifyOtp() {
    final entered = d1.value + d2.value + d3.value + d4.value;
    // if (entered == loginCtrl.otpCode.value) {
    //   _timer?.cancel();
    //   Get.back();
    //   Get.toNamed(AppRoutes.ASSESSMENTS);// close bottom sheet
    // } else {
    //   Get.snackbar('Error', 'Invalid OTP, please try again');
    // }
    Get.back();
    Get.toNamed(AppRoutes.ASSESSMENTS);
  }
}
