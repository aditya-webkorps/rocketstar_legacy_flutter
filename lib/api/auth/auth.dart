import 'dart:async';
import 'dart:convert';

import 'package:boldcast_v3/api/auth.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Auth {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Auth({required this.client, required this.dio});

  Future logout() async {
    // GET request.
    await dio.get(BoldcastUrls().logout);
  }

  Future<UsersResponse<String>> getToken() async {
    // Received token.
    String? _token;

    // Error object.
    CloudError? error;

    final String _data = json.encode({"session": AuthTokens.idToken});

    // GET request.
    final Response response = await dio.post(BoldcastUrls().getToken, data: _data);

    // Get decoded json.
    Map? data;
    if (response.data is Map) data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        _token = data['message'];
      } else if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: _token);
  }

  Future<UsersResponse<Map?>> login({
    required String credential1,
    required String credential2,
  }) async {
    // Error object.
    CloudError? error;

    // PUT request.
    final Response response = await dio.post(
      BoldcastUrls().loginUrl,
      data: json.encode({'email': credential1, 'password': credential2}),
    );

    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    if (parsedJson?['success'] is bool &&
        (!parsedJson?['success']) &&
        parsedJson?['message'] is String) {
      // Get data.
      error = CloudError(message: parsedJson?['message'] ?? '');
    }

    return UsersResponse(error: error, response: parsedJson);
  }

  Future<UsersResponse<Map?>> signup({
    required String credential1,
    required String credential2,
    required String credential3,
    required bool tocAccepted,
  }) async {
    // Error object.
    CloudError? error;

    // PUT request.
    final Response response = await dio.post(
      BoldcastUrls().signupUrl,
      data: json.encode({
        'email': credential1,
        'password': credential2,
        'passwordConfirm': credential3,
        'tocAccepted': tocAccepted,
      }),
    );

    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    if (parsedJson?['success'] is bool &&
        (!parsedJson?['success']) &&
        parsedJson?['message'] is String) {
      // Get data.
      error = CloudError(message: parsedJson?['message'] ?? '');
    }

    return UsersResponse(error: error, response: parsedJson);
  }

  Future<UsersResponse<Map?>> passwordReset({
    required String email,
  }) async {
    // Error object.
    CloudError? error;

    // PUT request.
    final Response response = await dio.post(
      BoldcastUrls().passwordReset,
      data: json.encode({"email": email}),
    );

    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    if (parsedJson?['success'] ?? false) {
      // Get data.
      error = CloudError(message: parsedJson?['message'] ?? '');
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: parsedJson?['message'] ?? '');
    }

    return UsersResponse(error: error, response: parsedJson);
  }

  Future<UsersResponse<Map?>> enterEmail({required String email}) async {
    // Error object.
    CloudError? error;

    // PUT request.
    final Response response = await dio.post(
      BoldcastUrls().loginSsoUrl,
      data: json.encode({"email": email}),
    );

    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    // Get error.
    if ((parsedJson?['success'] ?? false) && parsedJson?['message'] is String) {
      error = CloudError(message: parsedJson?['message'] ?? '');
    }

    return UsersResponse(error: error, response: parsedJson);
  }

  Future<UsersResponse<String?>> sendEmailVerification(String email) async {
    CloudError? error;

    Response? response = await dio.post(
      BoldcastUrls().resendEmailConfirmation,
      data: json.encode({"email": email}),
    );

    Map _data = response.data;

    String? _responseMessage;
    if (_data['message'] is String && _data['message']?.isNotEmpty) {
      if (!_data['success']) {
        error = CloudError(message: _data['message']);
      }
      //  else if (_data['success']) {
      //   _responseMessage = _data['message'];
      // }
    }
    return UsersResponse(error: error, response: _responseMessage);
  }
}
