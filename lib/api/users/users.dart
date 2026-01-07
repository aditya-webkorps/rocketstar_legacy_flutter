import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/model/cloud_error.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Users {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Users({required this.client, required this.dio});

  Future<UsersResponse<Map>> getUserInformation() async {
    // Error object.
    CloudError? error;

    // Received data.
    Map receivedData = {};

    // GET request.
    final Response response = await dio.get(BoldcastUrls().usersUrl);

    var parsedJson;
    if (response.data is Map) parsedJson = response.data;

    // Decode json to Map.
    // parsedJson = json.decode(response.data);
    if (parsedJson != null) {
      // If request status is true.
      if (parsedJson['success'] != null && parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      } else {
        // Get error message.
        error = CloudError(message: parsedJson['message']);
      }
    }
    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> updateUserInfo({
    required UserPersonal user,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    Map? receivedData = {};

    // User object convert to json.
    final String encodedJson = json.encode({
      "isEmailEnabled": user.isEmailEnabled,
      "isPhoneEnabled": user.isPhoneEnabled,
      "phoneNumber": user.phoneNumber,
      "firstName": user.firstName,
      "lastName": user.lastName
    });

    // PUT request.
    final Response response =
        await dio.put(BoldcastUrls().usersUrl, data: encodedJson);

    // Decode json to Map.
    // Map parsedJson = json.decode(response.data);
    Map parsedJson = response.data;

    // If request status is true.
    if (parsedJson['success'] as bool) {
      // Get data.
      receivedData = parsedJson['message'];
    } else if (!parsedJson['success']) {
      // Get data.
      error = CloudError(message: parsedJson['message']);
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: parsedJson['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> changePassword() async {
    // Error object.
    CloudError? error;

    // Received data.
    Map? receivedData;

    // POST request.
    final Response response = await dio.post(BoldcastUrls().userPasswordUrl);

    // If request has been successfully.
    if (response.statusCode == HttpStatus.ok) receivedData = response.data;
    return UsersResponse(error: error, response: receivedData);
  }

  Future getInvitations() async {
    CloudError? error;

    List? receivedData;
    Map? parsedJson;

    final Response response = await dio.get(BoldcastUrls().userInvitations);

    if (response.statusCode == HttpStatus.ok) parsedJson = response.data;

    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      } else {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future addDeviceForPushNotification({String? token}) async {
    // Error object.
    CloudError? error;

    // Received data.
    Map? receivedData;

    if (token == null && (token ?? '').isEmpty) return null;

    final String encodedJson = json.encode({"token": token});

    // POST request.
    final Response response =
        await dio.post(BoldcastUrls().addUserForPushDevice, data: encodedJson);

    // If request has been successfully.
    if (response.statusCode == HttpStatus.ok) receivedData = response.data;

    return UsersResponse(error: error, response: receivedData);
  }
}

/// Wrapper class for User releated API call responses.
class UsersResponse<T> {
  final T? response;
  final CloudError? error;

  UsersResponse({this.response, this.error});
}
