import 'package:boldcast_v3/api/auth.dart';

/// Contains header values for Cloud Client.
/// Stores the headers inside static class members, so
///  can be assecced without initializing the Headers class.
class ApiHeaders {
  /// Value for `Accept` header
  static const String accept = 'application/json';

  /// Value for `contentType` header
  static const String contentType = 'application/json';

  static const String postContentType = 'application/x-www-form-urlencoded';

  static String get authorization => 'Bearer ${AuthTokens.idToken}';
}
