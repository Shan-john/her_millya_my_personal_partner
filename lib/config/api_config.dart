import 'constants.dart';

class ApiConfig {
  static String get baseUrl => AppConstants.backendBaseUrl;

  static Uri chatUri() => Uri.parse('$baseUrl${AppConstants.chatEndpoint}');
  static Uri memoryUri() => Uri.parse('$baseUrl${AppConstants.memoryEndpoint}');
  static Uri healthUri() => Uri.parse('$baseUrl${AppConstants.healthEndpoint}');
  static Uri memoryRecallUri() =>
      Uri.parse('$baseUrl${AppConstants.memoryEndpoint}/recall');

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
}
