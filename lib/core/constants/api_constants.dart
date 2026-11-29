class ApiConstants {
  // Endpoint API melalui Ngrok
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://unbraided-greeter-giddy.ngrok-free.dev/api',
  );

  // Endpoint Auth
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String sendForgotPasswordOtp = '$baseUrl/auth/forgot-password/send-otp';
  static const String resetForgotPassword = '$baseUrl/auth/forgot-password/reset';

  // Endpoint PUPR Lapangan
  static const String puprTasks = '$baseUrl/pupr/tasks';
  static String puprProgress(String id) => '$baseUrl/pupr/tasks/$id/progress';

  // Endpoint Master Data
  static const String kecamatan = '$baseUrl/kecamatan';
  static const String desa = '$baseUrl/desa';
  static const String jalan = '$baseUrl/jalan';
  static const String kategori = '$baseUrl/kategori';

  // Endpoint Laporan
  static const String laporan = '$baseUrl/laporan';

  // Endpoint Notifikasi
  static const String notifications = '$baseUrl/notifications';
  static String markNotificationRead(String id) =>
      '$baseUrl/notifications/$id/read';
  static const String markAllNotificationsRead =
      '$baseUrl/notifications/read-all';
}
