import 'dart:math';

class OtpService {
  static String generateOtp() {
    Random random = Random();
    int otp = 1000 + random.nextInt(9000);
    return otp.toString();
  }
}
