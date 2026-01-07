import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Notifications {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Notifications({
    required this.client,
    required this.dio,
  });

  Future<UsersResponse<Map>> getNotification({
    required int notificationId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Notification url.
    final String _url = '${BoldcastUrls().notificationsUrl}/$notificationId';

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

  Future<UsersResponse<Map>> editNotification({
    required int? notificationId,
    required Map notificationObject,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Notification url.
    final String _url = '${BoldcastUrls().notificationsUrl}$notificationId/';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode(notificationObject),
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

  Future<UsersResponse<Map>> addNotification({
    required Map notificationObject,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Notification url.
    final String _url = '${BoldcastUrls().notificationsUrl}';

    // PUT request.
    final Response response = await dio.post(
      _url,
      data: json.encode(notificationObject),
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

  Future<UsersResponse<Map>> lock({
    required int? notificationId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get Url/
    final String url =
        '${BoldcastUrls().notificationsUrl}$notificationId/${BoldcastUrls().lock}';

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

  Future<UsersResponse<List>> getRecords({
    required int? notificationId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Get Url/
    final String url =
        '${BoldcastUrls().notificationsUrl}$notificationId${BoldcastUrls().records}';

    // POST request.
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

  Future<UsersResponse<List>> getNotifications({
    required String workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url =
        '${BoldcastUrls().notificationsUrl}?workspaceId=$workspaceId';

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

  Future<UsersResponse<Map>> deleteNotification({
    required int? notificationId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // get url.
    final String url = '${BoldcastUrls().notificationsUrl}$notificationId/';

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

  Future<UsersResponse<Map>> resendNotification({
    required int? notificationId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // get url.
    final String url =
        '${BoldcastUrls().notificationsUrl}$notificationId${BoldcastUrls().resend}';

    // PUT request.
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

  Future<UsersResponse<List>> getDisplayTypes() async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().notificationsDisplayTypesUrl}';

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

  Future<UsersResponse<List>> getTypes() async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Playlist url.
    final String _url = '${BoldcastUrls().notificationsTypesUrl}';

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
}
