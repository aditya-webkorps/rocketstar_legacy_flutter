import 'dart:io';
import 'dart:async';
import 'dart:convert';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:flutter/material.dart';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:http_parser/http_parser.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Workspaces {
  final http.Client client;
  final Dio dio;

  /// Workspaces API default constructor.
  Workspaces({required this.client, required this.dio});

  Future<UsersResponse<List>> getWorkspaces() async {
    List? data;

    // Error object.
    CloudError? error;
    try {
      // GET request.
      final Response res = await dio.get(BoldcastUrls().workspacesUrl);

      // Get decode json.
      Map decodedJson = res.data;

      // If request status is true.
      if (decodedJson['success']) data = decodedJson['message'];
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: data);
  }

  Future<UsersResponse<List>> getWorkspacesWithAccountId({
    required num id,
  }) async {
    // lost o
    List? data;
    // Error object.
    CloudError? error;
    // Get url.˝
    final String url =
        '${BoldcastUrls().accountsUrl}$id${BoldcastUrls().workspaces}';
    try {
      // Get request.
      final Response res = await dio.get(url);

      // Decode json.
      Map decodedJson = res.data;

      // If request status is true.
      if (decodedJson['success']) {
        // Get data.
        data = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: data);
  }

  Future<UsersResponse<List>> getConnections({
    required String workspaceId,
  }) async {
    // lost o
    List? data;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().connections}';

    try {
      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      Map decodedJson = res.data;

      // If request status is true.
      if (decodedJson['success']) {
        // Get data.
        data = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: data);
  }

  Future<UsersResponse<Map>> getPermissions({
    required String workspaceId,
  }) async {
    // lost o
    Map? data;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().permissions}';

    try {
      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success']) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!decodedJson?['success']) {
        // Get data.
        error = CloudError(message: decodedJson?['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: data);
  }

  Future<UsersResponse<Map>> updateWorkspace({
    required num? workspaceId,
    required Map<String, String> data,
  }) async {
    // Received data.
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url = '${BoldcastUrls().workspacesUrl}$workspaceId/';

    try {
      // PUT request.
      final Response res = await dio.put(url, data: json.encode(data));

      // Decode json.
      Map decodedJson = res.data;

      // If response is true.
      if (decodedJson['success']) {
        // Get data.
        receivedData = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> deleteWorkspace({
    required num? workspaceId,
  }) async {
    // Received data.
    bool? receivedData;

    // Cloud error.
    CloudError? error;

    // Get url.
    final String url = '${BoldcastUrls().workspacesUrl}$workspaceId/';

    // DELETE request.
    final Response res = await dio.delete(url);

    // Decode json.
    Map decodedJson = res.data;

    // If request status is true.
    if (decodedJson['success']) {
      // Get data.
      receivedData = decodedJson['message'];
    } else if (!decodedJson['success']) {
      // Get data.
      error = CloudError(message: decodedJson['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> addWorkspace({
    required num? accountId,
    required String workspaceName,
    required UserBasicWithGroup? member,
  }) async {
    // Received data.
    Map? receivedData;

    // Error object,
    CloudError? error;

    // get url.
    final String url = '${BoldcastUrls().workspacesUrl}';

    try {
      // POST request
      final Response res = await dio.post(
        url,
        data: json.encode(
          {
            'workspaceName': workspaceName,
            'accountId': accountId,
            'initialMembers': [member?.id]
          },
        ),
      );

      // Decode json.
      Map decodedJson = res.data;

      // If request status is true.
      if (decodedJson['success']) {
        // Get data.
        receivedData = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getWorkspaceMembers({
    required num? workspaceId,
  }) async {
    // Received data.
    List? receivedData;

    // Cloud error.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().members}';

    try {
      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      Map decodedJson = res.data;

      // If request status is true.
      if (decodedJson['success']) {
        // Get data.
        receivedData = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> addMember({
    required num? workspaceId,
    required Map data,
  }) async {
    // Received data.
    bool? receivedData;

    // Cloud error.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().members}';

    try {
      // POST request.
      final Response res = await dio.post(
        url,
        data: json.encode(data),
      );

      // Decode json.
      Map decodedJson = res.data;
      receivedData = decodedJson['success'];
      // If request status is true.
      if (!receivedData!) {
        // Get error.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> removeMember({
    required num? workspaceId,
    required num? memberId,
  }) async {
    // Received data.
    bool? receivedData;

    // Cloud error.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().members}$memberId/';
    try {
      // DELETE request.
      final Response res = await dio.delete(url);

      // Decode json.
      Map decodedJson = res.data;
      receivedData = decodedJson['success'];

      // If request status is true.
      if (!receivedData!) {
        // Get error.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> updateWorkspaceLogo({
    required num? workspaceId,
    required File file,
  }) async {
    // Received data.
    bool imageHasBeenUpdeted = false;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().logo}';

    try {
      final Uri uri = Uri.parse(url);

      final http.MultipartRequest request = http.MultipartRequest("POST", uri);

      final http.MultipartFile multipartFile =
          await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: MediaType('image', 'png'),
      );

      request.files.add(multipartFile);
      request.headers.addAll({
        'Authorization': ApiHeaders.authorization,
        'Content-type': 'multipart/form-data'
      });

      await request.send();
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: imageHasBeenUpdeted);
  }
}
