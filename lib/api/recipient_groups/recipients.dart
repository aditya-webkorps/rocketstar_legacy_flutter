import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class RecipientsAPI {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  RecipientsAPI({required this.client, required this.dio});

  Future<UsersResponse<List>> getRecipients({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().recipientsUrl}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(url);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getRecipientsInvitations({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().recipientsInvitations}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(url);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getGroupsRecipients({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().recipientGroupsUrl}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(url);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getRecipientsWithGroupId({
    required int recipientGroupId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().recipientGroupsUrl}$recipientGroupId/${BoldcastUrls().recipients}';

    // GET request.
    final Response response = await dio.get(url);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> updateRecipient({
    required int recipientId,
    List<int?>? recipientGroups,
    String? firstName,
    String? lastName,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String _data = json.encode({
      "firstName": firstName,
      "lastName": lastName,
      "recipientGroups": recipientGroups,
    });

    // Put url.
    final String url = '${BoldcastUrls().recipientsUrl}$recipientId/';

    // PUT request.
    final Response response = await dio.put(url, data: _data);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> addRecipient({
    required String email,
    required num? workspaceId,
    required int recipientGroupId,
    String? firstName,
    String? lastName,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String _data = json.encode({
      "firstName": firstName,
      "lastName": lastName,
      "recipientGroupId": recipientGroupId,
      "recipientGroups": [recipientGroupId],
      "workspaceId": workspaceId,
      "email": email,
    });

    // Put url.
    final String url = '${BoldcastUrls().recipientsUrl}';

    // POST request.
    final Response response = await dio.post(
      url,
      data: _data,
    );

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> resendInvitation({
    required int recipientId,
  }) async {
    bool? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url = '${BoldcastUrls().recipientsInvitations}$recipientId/';

    // POST request.
    final Response response = await dio.post(
      url,
      data: json.encode({}),
    );

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> deleteInvitation({
    required int recipientId,
  }) async {
    bool? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url = '${BoldcastUrls().recipientsInvitations}$recipientId/';

    // DELETE request.
    final Response response = await dio.delete(
      url,
      data: json.encode({}),
    );

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> sendInvitation({
    required int? workspaceId,
    required String email,
    List<int?>? groups,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url = '${BoldcastUrls().recipientsUrl}';

    // POST request.
    final Response response = await dio.post(
      url,
      data: json.encode({
        'email': email,
        'recipientGroups': groups,
        'workspaceId': workspaceId,
      }),
    );

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> removeRecipient({
    required int recipientId,
  }) async {
    bool? receivedData;

    // Error object.
    CloudError? error;

    // Put url.
    final String url = '${BoldcastUrls().recipientsUrl}$recipientId/';

    // DELETE request.
    final Response response = await dio.delete(url);

    // Decode json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }
}
