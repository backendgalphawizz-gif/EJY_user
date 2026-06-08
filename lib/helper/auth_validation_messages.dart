/// English-only validation and OTP feedback for auth screens.
class AuthValidationMessages {
  AuthValidationMessages._();

  static const String enterPhone = 'Please enter your mobile number';
  static const String phoneTenDigits = 'Mobile number must be 10 digits';
  static const String enterValidPhone = 'Please enter a valid mobile number';
  static const String enterValidOtp = 'Please enter a valid 4-digit OTP';
  static const String wrongOtp = 'Wrong OTP';
  static const String invalidOtp = 'Invalid OTP. Please try again';
  static const String expiredOtp =
      'OTP expired. Please resend OTP and try again';
  static const String otpSent = 'OTP sent successfully';
  static const String otpResent = 'OTP resent successfully';
  static const String otpVerified = 'OTP verified successfully';
  static const String unableSendOtp = 'Unable to send OTP. Please try again';
  static const String unableResendOtp =
      'Unable to resend OTP. Please try again';
  static const String verifyPhoneFirst =
      'Please verify your phone number first';
  static const String emailRequired = 'Email is required';
  static const String enterValidEmail = 'Please enter a valid email address';
  static const String unableSendRecoveryEmail =
      'Unable to send recovery email. Please try again';
  static const String loginFailed = 'Login failed. Please try again';
  static const String passwordRequired = 'Password is required';
  static const String confirmPasswordRequired = 'Confirm password is required';
  static const String passwordMismatch = 'Passwords do not match';
  static const String firstNameRequired = 'First name is required';
  static const String lastNameRequired = 'Last name is required';
  static const String phoneRequired = 'Mobile number is required';
  static const String passwordResetFailed =
      'Unable to reset password. Please try again';

  static String apiOrDefault(String? apiMessage, String fallback) {
    if (apiMessage != null &&
        apiMessage.trim().isNotEmpty &&
        _isMostlyEnglish(apiMessage)) {
      return apiMessage.trim();
    }
    return fallback;
  }

  /// Always returns a clear English OTP-related message.
  static String otpError(String? apiMessage) {
    if (apiMessage == null || apiMessage.trim().isEmpty) {
      return wrongOtp;
    }
    final lower = apiMessage.toLowerCase();
    if (lower.contains('expir')) return expiredOtp;
    if (lower.contains('invalid') ||
        lower.contains('wrong') ||
        lower.contains('incorrect') ||
        lower.contains('mismatch') ||
        lower.contains('not match')) {
      return wrongOtp;
    }
    if (lower.contains('required') || lower.contains('enter')) {
      return enterValidOtp;
    }
    if (_isMostlyEnglish(apiMessage)) return apiMessage.trim();
    return wrongOtp;
  }

  static String sendOtpResult(
    String? apiMessage, {
    required bool success,
    bool isResend = false,
  }) {
    if (success) {
      if (apiMessage != null &&
          apiMessage.trim().isNotEmpty &&
          _isMostlyEnglish(apiMessage)) {
        return apiMessage.trim();
      }
      return isResend ? otpResent : otpSent;
    }
    if (apiMessage != null &&
        apiMessage.trim().isNotEmpty &&
        _isMostlyEnglish(apiMessage)) {
      return apiMessage.trim();
    }
    return isResend ? unableResendOtp : unableSendOtp;
  }

  static bool _isMostlyEnglish(String text) {
    final letters = text.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return letters.length >= 3;
  }
}
