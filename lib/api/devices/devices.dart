import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Devices {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Devices({required this.client, required this.dio});

  Future<UsersResponse<List>> getDevicesByWorkspaceId({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().devicesUrl}?workspaceId=$workspaceId';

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

  Future<UsersResponse<Map>> createDevice({
    required String deviceName,
    required String? code,
    required int workspaceId,
    int? deviceGroupId,
    int? playlistId,
    List? sources,
    List? schedules,
    required int? typeId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    String encodedJson = json.encode({
      'deviceName': deviceName,
      'code': code,
      'workspaceId': workspaceId,
      'groupId': deviceGroupId,
      'playlistId': playlistId,
      'typeId': typeId,
      'sources': sources,
      'schedules': schedules,
    });

    // POST request.
    final Response response = await dio.post(
      BoldcastUrls().devicesUrl,
      data: encodedJson,
    );

    // Get decoded json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
      if (!data['success']) {
        // Get Error.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> updateDevice({
    required int? deviceId,
    String? deviceName,
    String? timezoneKey,
    bool? notificationsEnabled,
    int? deviceOrientation,
    int? statusId,
    int? groupId,
    bool? isLocked,
    int? playlistId,
    List? sources,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    Map _data = {};
    if (deviceName != null) _data['deviceName'] = deviceName;
    if (timezoneKey != null) _data['timezoneKey'] = timezoneKey;
    if (notificationsEnabled != null)
      _data['notificationsEnabled'] = notificationsEnabled;
    if (deviceOrientation != null)
      _data['deviceOrientationId'] = deviceOrientation;
    if (statusId != null) _data['statusId'] = statusId;
    if (groupId != null) _data['groupId'] = groupId;
    if (isLocked != null) _data['isLocked'] = isLocked;
    if (playlistId != null) _data['playlistId'] = playlistId;
    if (sources != null) _data['sources'] = sources;

    final String encodedJson = json.encode(_data);

    final String url = '${BoldcastUrls().devicesUrl}$deviceId/';

    // PUT request.
    final Response response = await dio.put(
      url,
      data: encodedJson,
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

  Future<UsersResponse<Map>> getDevice({
    required int? deviceId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().devicesUrl}$deviceId/';

    // PUT request.
    final Response response = await dio.get(url);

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

  Future<UsersResponse<Map>> createVirtualDevice({
    required String deviceName,
    required int workspaceId,
    int? deviceGroupId,
    int? playlistId,
    File? image,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Encode jsone.
    final String encodedJson = json.encode({
      'deviceName': deviceName,
      'workspaceId': workspaceId,
      'groupId': deviceGroupId,
      'playlistId': playlistId,
    });

    // Get url.
    final String url = '${BoldcastUrls().devicesUrl}${BoldcastUrls().virtual}';

    // POST request.
    final Response response = await dio.post(
      url,
      data: encodedJson,
    );

    // Decode json.
    Map? parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      }
      if (!parsedJson['success']) {
        // Get Error.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> assignSchedule({
    required List<Map<String, int?>> schedules,
    required int? deviceId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // Schedule url.
    final String url =
        '${BoldcastUrls().devicesUrl}$deviceId${BoldcastUrls().schedules}';

    final String encodedJson = json.encode({"schedules": schedules});

    // POST request.
    final Response response = await dio.post(
      url,
      data: encodedJson,
    );

    // Get decoded json.
    Map data = response.data;

    status = data['success'];

    if (!status!) {
      // Get data.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> reorderDevices({
    required List<Map<String, int?>>? reorderedData,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().devicesUrl}${BoldcastUrls().orders}';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode({"devices": reorderedData}),
    );

    // Get decoded json.
    Map data = response.data;

    receivedStatus = data['success'];

    // If resonse status is false.
    if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedStatus);
  }

  Future<UsersResponse<Map>> lockDevice({
    required int? deviceId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;
    // URL
    final String url =
        '${BoldcastUrls().devicesUrl}$deviceId/${BoldcastUrls().lock}';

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

  Future<UsersResponse<bool>> deleteDevice({
    required int? deviceId,
  }) async {
    bool? receivedData = false;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().devicesUrl}$deviceId/';

    // Delete request.
    final Response response = await dio.delete(url);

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

  Future<UsersResponse<bool>> changeDeviceImage({
    required int? deviceId,
    required File? image,
  }) async {
    bool updated = false;

    // Error object.
    CloudError? error;

    if (image?.path == null) return UsersResponse(response: updated);

    final String url =
        '${BoldcastUrls().devicesUrl}$deviceId/${BoldcastUrls().deviceImage}';

    final Uri uri = Uri.parse(url);

    final http.MultipartRequest request = http.MultipartRequest("POST", uri);

    final http.MultipartFile multipartFile = await http.MultipartFile.fromPath(
      'file',
      image!.path,
      contentType: MediaType('image', 'png'),
    );

    request.files.add(multipartFile);
    request.headers.addAll({
      'Authorization': ApiHeaders.authorization,
      'Content-type': 'multipart/form-data'
    });

    var response = await request.send();
    if (response.statusCode == HttpStatus.ok) updated = true;

    return UsersResponse(error: error, response: updated);
  }
}
