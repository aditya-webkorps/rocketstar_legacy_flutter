import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Invitations {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Invitations({required this.client, required this.dio});

  Future<UsersResponse<List>> getInvitations({required num accountId}) async {
    // Error object.
    CloudError? error;

    // Received data.
    List? receivedData = [];

    // GET request.
    final Response response =
        await dio.get('${BoldcastUrls().invitationUrl}?accountId=$accountId');

    // Get decoded json.
    Map data = response.data;

    // If request status is true.
    if (data['success'] as bool) {
      // Get data.
      receivedData = data['message'] as List?;
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> inviteUsetToJoinAccount({
    required num accountId,
    required String email,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    Map? receivedData;

    // POST request.
    final Response response = await dio.post(
      '${BoldcastUrls().invitationUrl}',
      data: json.encode({
        "accountId": accountId.toInt(),
        "email": email,
        "workspaceGroupIds": [],
      }),
    );

    // Get decoded json
    Map data = response.data;

    // If request status is true.
    if (data['success'] as bool) {
      // Get data.
      receivedData = data['message'];
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> resendInvitation({
    required num? invitationId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool massageHasBeenSent = false;

    // POST request.
    final Response response =
        await dio.post('${BoldcastUrls().invitationUrl}$invitationId/');

    // Get decoded json.
    Map data = response.data;

    // If request status is true.
    if (data['success'] as bool) {
      // Get data.
      massageHasBeenSent = data['message'];
    }
    // If request status is false.
    else {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: massageHasBeenSent);
  }

  Future<UsersResponse<bool>> acceptInvitation({
    required List identifiers,
  }) async {
    CloudError? error;
    bool? status = false;

    final Response response = await dio.post(
      '${BoldcastUrls().acceptInvitationPath}',
      data: json.encode({"invitations": identifiers}),
    );

    Map data = response.data;

    status = data['success'] as bool?;

    if (!status!) error = CloudError(message: data['message']);

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> deleteInvitation({
    required num? invitationId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool? status = false;

    // DELETE request.
    final Response response =
        await dio.delete('${BoldcastUrls().invitationUrl}$invitationId/');

    // Decode json to Map.
    Map data = response.data;

    status = data['success'] as bool?;

    // If request status is false.
    if (!status!)
      // Get error message.
      error = CloudError(message: data['message']);

    return UsersResponse(error: error, response: status);
  }
}
