import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Schedules {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Schedules({required this.client, required this.dio});

  Future<UsersResponse<Map>> addSchedule({
    required int workspaceId,
    required String? scheduleName,
    required double? start,
    required double? end,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Schedules url
    final String _url = '${BoldcastUrls().schedulesUrl}';

    // Parse data.
    final String encodedJson = json.encode({
      "scheduleName": scheduleName,
      "startDate": start,
      "endDate": end,
      "workspaceId": workspaceId,
    });

    // POST request.
    final Response response = await dio.post(
      _url,
      data: encodedJson,
    );

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success']) {
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getSchedules({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Schedules url
    final String _url =
        '${BoldcastUrls().schedulesUrl}?workspaceId=$workspaceId';

    // Add header.
    Map _headers = dio.options.headers;
    _headers["Authorization"] = ApiHeaders.authorization;

    // GET request.
    final Response response = await dio.get(
      _url,
    );

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success']) {
      // Get error.
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getScheduledPlaylists({
    required int scheduleId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    final String _url =
        '${BoldcastUrls().schedulesV2Url}$scheduleId${BoldcastUrls().shedulesPlaylistsEndpoint}';

    // Add header.
    Map _headers = dio.options.headers;
    _headers["Authorization"] = ApiHeaders.authorization;

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success']) {
      // Get error.
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> updateScheduledPlaylists({
    required int? scheduleId,
    required List<Map> playlists,
  }) async {
    List? receivedData = [];

    // Error object.
    CloudError? error;

    // Schedules url
    final String _url =
        '${BoldcastUrls().schedulesV2Url}$scheduleId${BoldcastUrls().shedulesPlaylistsEndpoint}';

    // PUT request.
    final Response response = await dio.post(
      _url,
      data: json.encode({"playlists": playlists}),
    );

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success'])
      receivedData = data['message'];

    // If resonse status is false.
    else if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> deleteSchedule({
    required int? scheduleId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // Schedule url.
    final String url = '${BoldcastUrls().schedulesUrl}$scheduleId/';

    // Add header.
    Map _headers = dio.options.headers;
    _headers["Authorization"] = ApiHeaders.authorization;

    // DELETE request.
    final Response response = await dio.delete(url);

    // Get decoded json.
    Map data = response.data;

    status = data['success'];

    if (!status!) {
      // Get data.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<Map>> getSchedule({
    required int scheduleId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Schedule url.
    final String url = '${BoldcastUrls().schedulesUrl}$scheduleId/';

    // GET request.
    final Response response = await dio.get(url);

    // Get decoded json.
    Map data = response.data;

    if (data['success']) {
      // Get data.
      receivedData = data['message'];
    } else if (!data['success']) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> updateSchedule({
    required int? scheduleId,
    required String scheduleName,
    required double? start,
    required double? end,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // Schedule url.
    final String url = '${BoldcastUrls().schedulesUrl}$scheduleId/';

    final String encodedJson = json.encode({
      "scheduleName": scheduleName,
      "startDate": start?.toInt(),
      "endDate": end?.toInt(),
    });

    // PUT request.
    final Response response = await dio.put(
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

  Future<UsersResponse<bool>> assign({
    required List<Map<String, int?>> devices,
    required int? scheduleId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // Schedule url.
    final String url =
        '${BoldcastUrls().schedulesUrl}$scheduleId${BoldcastUrls().assign}';

    final String encodedJson = json.encode({"devices": devices});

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

  Future<UsersResponse<bool>> reorderSchedules({
    required List<Map<String, int?>>? reorderedData,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url =
        '${BoldcastUrls().schedulesUrl}${BoldcastUrls().orders}';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode({"schedules": reorderedData}),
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
}
