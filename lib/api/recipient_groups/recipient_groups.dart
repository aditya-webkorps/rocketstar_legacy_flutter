import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class RecipientsGroups {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  RecipientsGroups({required this.client, required this.dio});

  Future<UsersResponse<Map>> deleteRecipientGroup({
    required int? recipientGroupId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // get url.
    final String url = '${BoldcastUrls().recipientGroupsUrl}$recipientGroupId/';

    // PUT request.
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

  Future<UsersResponse<Map>> updateRecipientGroup({
    required int? recipientGroupId,
    String? groupName,
    List<String>? tags,
    int? playlistId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Encode jssn.
    final String encodedJson = json.encode({
      'playlistId': playlistId,
      'tags': tags,
      'groupName': groupName,
    });

    // get url.
    final String url = '${BoldcastUrls().recipientGroupsUrl}$recipientGroupId/';

    // PUT request.
    final Response response = await dio.put(url, data: encodedJson);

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

  Future<UsersResponse<List>> inviteRecipientsToDownloadTheApp({
    required int recipientGroupId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get data.
    final Map _data = {};

    // Encode jssn.
    final String encodedJson = json.encode(_data);

    // Get url.
    final String url =
        '${BoldcastUrls().recipientGroupsUrl}$recipientGroupId/${BoldcastUrls().invite}';

    // POST request.
    final Response response = await dio.post(url, data: encodedJson);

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

  Future<UsersResponse<Map>> addRecipientGroup({
    required String? groupName,
    required int? workspaceId,
    List<String>? tags,
    int? playlistId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Encode jssn.
    final String encodedJson = json.encode({
      'playlistId': playlistId,
      'tags': tags,
      'groupName': groupName,
      'workspaceId': workspaceId,
    });

    // get url.
    final String url = '${BoldcastUrls().recipientGroupsUrl}';

    // PUT request.
    final Response response = await dio.post(url, data: encodedJson);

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

  Future<UsersResponse<List>> getRecipientsGroups({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().recipientGroupsUrl}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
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

  Future<UsersResponse<List>> getGroupsNotifications({
    required int groupId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Group notification url.
    final String _url =
        '${BoldcastUrls().recipientGroupsUrl}$groupId/${BoldcastUrls().notifications}';

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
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

  Future<UsersResponse<Map>> lockRecipientGroups({
    required int? recipientGroupId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get Url/
    final String url =
        '${BoldcastUrls().recipientGroupsUrl}$recipientGroupId/${BoldcastUrls().lock}';

    // POST request.
    final Response response = await dio.post(url);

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
