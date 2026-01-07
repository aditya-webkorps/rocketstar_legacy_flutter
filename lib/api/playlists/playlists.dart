import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Playlists {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Playlists({required this.client, required this.dio});

  Future<UsersResponse<List>> getPlaylistsByWorkspaceId({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().playlists}?workspaceId=$workspaceId';

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
    Map? data;
    if (response.data is Map) data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      } else if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> reorderPlaylists({
    required List<Map<String, int?>>? reorderedData,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().playlists}${BoldcastUrls().orders}';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode({"playlists": reorderedData}),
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

  Future<UsersResponse<Map>> addPlaylists({
    required int? workspaceId,
    required String name,
    required int? templateId,
    required String description,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({
      'workspaceId': workspaceId,
      'name': name,
      'templateId': templateId,
      'description': description,
    });

    // POST request.
    final Response response = await dio.post(
      BoldcastUrls().playlists,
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
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> lockPlaylist({
    required int? playlistId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().playlists}$playlistId${BoldcastUrls().lock}';

    // POST request.
    final Response response = await dio.post(url);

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

  Future<UsersResponse<Map>> copyPlaylist({
    required int? workspaceId,
    required String playlistId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({'workspaceId': workspaceId});

    final String url =
        '${BoldcastUrls().playlists}$playlistId/${BoldcastUrls().copy}';

    // POST request.
    final Response response = await dio.post(
      url,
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
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> updatePlaylist({
    required String playlistName,
    required String description,
    required String playlistId,
    bool? isLocked,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({
      'playlistName': playlistName,
      'description': description,
      'isLocked': isLocked,
    });

    final String url = '${BoldcastUrls().playlists}$playlistId/';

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

  Future<UsersResponse<bool>> deletePlaylist({
    required int? playlistId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().playlists}$playlistId/';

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

  Future<UsersResponse<Map>> getPlaylist({
    required int? playlistId,
  }) async {
    bool? status = false;

    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().playlists}$playlistId/';

    // GET request.
    final Response response = await dio.get(
      url,
    );

    // Get decoded json.
    Map data = response.data;

    status = data['success'];
    if (status!) {
      // Get data.
      receivedData = data['message'];
    } else if (!status) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> addTags({
    required int? playlistId,
    required List? tags,
  }) async {
    bool? status = false;

    List? receivedData;

    // Error object.
    CloudError? error;

    final String url =
        '${BoldcastUrls().playlists}$playlistId/${BoldcastUrls().tags}';
    final String encodedJson = json.encode({"tags": tags});

    // POST request.
    final Response response = await dio.post(
      url,
      data: encodedJson,
    );
    // Get decoded json.
    Map data = response.data;

    status = data['success'];

    if (status!) {
      // Get data.
      receivedData = data['message'];
    } else if (!status) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }
}
