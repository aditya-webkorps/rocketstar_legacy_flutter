import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Favorites {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Favorites({required this.client, required this.dio});

  Future<UsersResponse<List>> getFavorites({
    required String resourceType,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    List? receivedData;

    bool? status;

    // DELETE request.
    final Response response =
        await dio.get('${BoldcastUrls().favorites}?resourceType=$resourceType');

    // Get decoded json.
    Map data = response.data;

    status = data['success'] as bool?;

    // If request status is true.
    if (status!) {
      // Get data
      receivedData = data['message'];
    }
    // If request status is false.
    else if (!status) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> addPlaylist({
    required int? resourceId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool? status;

    // POST request.
    final Response response = await dio.post(
      '${BoldcastUrls().favoritePlaylist}',
      data: json.encode({'resourceId': resourceId}),
    );

    // Get decoded json.
    Map parsedJson = response.data;

    status = parsedJson['success'] as bool?;

    // If request status is false.
    if (!status!) {
      // Get error message.
      error = CloudError(message: parsedJson['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> addSlide({
    required int? slideId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool? status;

    // POST request.
    final Response response = await dio.post(
      '${BoldcastUrls().favoriteSlide}',
      data: json.encode({'resourceId': slideId}),
    );

    // Decode json to Map.
    Map data = response.data;

    status = data['success'] as bool?;

    // If request status is false.
    if (!status!) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> deletePlaylist({
    required int? playlistId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool? status;

    // POST request.
    final Response response =
        await dio.delete('${BoldcastUrls().favoritePlaylist}$playlistId/');

    // Decode json to Map.
    Map data = response.data;

    status = data['success'] as bool?;

    // If request status is false.
    if (!status!) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> deleteSlide({
    required int? slideId,
  }) async {
    // Error object.
    CloudError? error;

    // Received data.
    bool? status;

    // POST request.
    final Response response =
        await dio.delete('${BoldcastUrls().favoriteSlide}$slideId/');

    // Decode json to Map.
    Map data = response.data;

    status = data['success'] as bool?;

    // If request status is false.
    if (!status!) {
      // Get error message.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }
}
