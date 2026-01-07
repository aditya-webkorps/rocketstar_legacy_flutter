import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Report {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Report({required this.client, required this.dio});

  Future<UsersResponse<List>> getSlideReportsByWorkspaceId({
    required int workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().slideReport}';

    // GET request.
    final Response response = await dio.get(_url);

    // Decode json.
    Map? parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      }

      if (!parsedJson['success']) {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getPlaylistReportsByWorkspaceId({
    required int workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().playlistReport}';

    // GET request.
    final Response response = await dio.get(
      _url,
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
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getDeviceReportsByWorkspaceId({
    required int workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().devicesReport}';

    // GET request.
    final Response response = await dio.get(_url);

    // Decode json.
    Map? parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      }

      if (!parsedJson['success']) {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getSystemMessages() async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().messages}';

    // GET request.
    final Response response = await dio.get(_url);

    // Decode json.
    Map? parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      }

      if (!parsedJson['success']) {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> systemMessageMarkAsRead({
    required int messageId,
  }) async {
    bool _success = false;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().messages}$messageId/';

    // GET request.
    final Response response = await dio.put(_url);

    // Decode json.
    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success'] ?? false) {
        // Get data.
        _success = parsedJson['message'] ?? false;
      } else {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: _success);
  }

  Future<UsersResponse<List>> getWorkspaceTimeline({
    required int workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().timelineReport}';

    // GET request.
    final Response response = await dio.get(_url);

    // Decode json.
    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success']) {
        // Get data.
        receivedData = parsedJson['message'];
      }

      if (!parsedJson['success']) {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> getDeviceTimeline({
    required int workspaceId,
    required int deviceId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().reports}$deviceId${BoldcastUrls().timeline}';

    // GET request.
    final Response response = await dio.get(_url);

    // Decode json.
    Map? parsedJson;

    if (response.data is Map) parsedJson = response.data;

    // If resonse status is true.
    if (parsedJson != null) {
      if (parsedJson['success'] ?? false) {
        // Get data.
        receivedData = parsedJson['message'];
      } else if (!(parsedJson['success'] ?? true)) {
        // Get data.
        error = CloudError(message: parsedJson['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }
}
