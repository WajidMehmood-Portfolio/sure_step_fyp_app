class ApiConstants {
  // Auth API Base URL (Online - always works)
  static const String baseUrl = 'https://fyp-auth-api.onrender.com';
  
  // ✅ Ulcer Detection API - LIVE URL on Hugging Face
  static const String ulcerBaseUrl = 'https://dfu47404-ulcer-detection-api.hf.space';
  
  // Auth Endpoints
  static const String signup = '/api/signup';
  static const String login = '/api/login';
  static const String forgotPassword = '/api/password/forgot';
  static const String verifyResetToken = '/api/password/verify-token';
  static const String resetPassword = '/api/password/reset';
  static const String updateInfo = '/api/signup/info';
  
  // Ulcer Detection Endpoints
  static const String detectUlcer = '/api/ulcer/detect';
  static const String ulcerHistory = '/api/ulcer/history';
  static const String ulcerHealth = '/api/ulcer/health';
  
  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}