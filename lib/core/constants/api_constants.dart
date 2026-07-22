class ApiConstants {
  static const String baseUrl = 'http://localhost:3000'; // Change for production

  // Endpoints
  static const String notes = '/notes';
  static const String note = '/notes/{id}';
  static const String sync = '/notes/sync';

  // Headers
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Status codes
  static const int success = 200;
  static const int created = 201;
  static const int conflict = 409;
  static const int notFound = 404;
  static const int serverError = 500;
}
