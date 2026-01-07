import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class UserRequests {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  UserRequests({required this.client, required this.dio});

  Future<UsersResponse<List>> getUserRequests() async {
    // Error object.
    CloudError? error;

    // Received data.
    List? receivedData;

    // GET request.
    final Response response = await dio.get(BoldcastUrls().userRequestsUrl);

    // Get decoded json.
    Map data = response.data;

    if (data['success'] as bool) {
      // If request status is true.
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> addUserRequest({
    required int? requestType,
    required String comment,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    List? receivedData;

    final String encodedJson = json.encode({
      "requestTypeId": requestType,
      "summary": comment,
    });

    // POST request.
    final Response response =
        await dio.post(BoldcastUrls().userRequestsUrl, data: encodedJson);

    // Decode json to Map.
    Map data = response.data;

    // If request have an error.
    if (data['success']) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }
}
