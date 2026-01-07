import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class DevicesGroups {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  DevicesGroups({required this.client, required this.dio});

  Future<UsersResponse<List>> getDevicesGroupsByWorkspaceId({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // DeviceGroups url.
    final String _url =
        '${BoldcastUrls().devicesGroupsUrl}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(_url);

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

  Future<UsersResponse<Map>> retrieveDevicesGroups({
    required int deviceGroupId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // DeviceGroups url.
    final String _url = '${BoldcastUrls().devicesGroupsUrl}$deviceGroupId';

    // GET request.
    final Response response = await dio.get(_url);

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

  Future<UsersResponse<Map>> createDeviceGroup({
    required int workspaceId,
    required String groupName,
    int? deviceGroupId,
    String? code,
    int? playlistId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({
      'workspaceId': workspaceId,
      'groupName': groupName,
      'deviceGroupId': deviceGroupId,
      'code': code,
      'playlistId': playlistId,
    });

    // POST request.
    final Response response =
        await dio.post(BoldcastUrls().devicesGroupsUrl, data: encodedJson);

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

  Future<UsersResponse<Map>> updateDeviceGroup({
    required int? statusId,
    required String groupName,
    required int? deviceGroupId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({
      'statusId': statusId,
      'groupName': groupName,
    });

    final String url = '${BoldcastUrls().devicesGroupsUrl}$deviceGroupId/';

    // PUT request.
    final Response response = await dio.put(url, data: encodedJson);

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

  Future<UsersResponse<bool>> changeStatus({
    required int statusId,
    required int? deviceGroupId,
  }) async {
    bool? receivedData = false;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({'statusId': statusId});

    final String url = '${BoldcastUrls().devicesGroupsUrl}$deviceGroupId/';

    // PUT request.
    final Response response = await dio.put(url, data: encodedJson);

    // Get decoded json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['success'];
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> deleteDeviceGroup({
    required int? deviceGroupId,
  }) async {
    bool? receivedData = false;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().devicesGroupsUrl}$deviceGroupId/';

    // Delete request.
    final Response response = await dio.delete(url);

    // Get decoded json.
    Map? parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['success'];
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> reorderDeviceGroups({
    required List<Map<String, int?>>? reorderedData,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url =
        '${BoldcastUrls().devicesGroupsUrl}${BoldcastUrls().orders}';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode({"deviceGroups": reorderedData}),
    );

    // Get decoded json.
    Map parsedJson = response.data;

    receivedStatus = parsedJson['success'];

    // If resonse status is false.
    if (!parsedJson['success']) {
      // Get error.
      error = CloudError(message: parsedJson['message']);
    }

    return UsersResponse(error: error, response: receivedStatus);
  }
}
