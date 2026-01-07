import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';

class GoogleResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// GoogleRecsourcesAPI API default constructor.
  GoogleResourcesAPI({required this.client, required this.dio});

  // create google maps integration
  Future<UsersResponse<Map>> createGoogleMapsIntegration({
    required String name,
    required String clientSecret,
    required String integrationType,
    required int expiresAt,
    required int workspaceId,
  }) async {
    bool? status = false;
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().integrationsUrl}${BoldcastUrls().client}$integrationType/';

    final String encodedJson = json.encode({
      "name": name,
      "clientSecret": clientSecret,
      "expiresAt": expiresAt,
      "workspaceId": workspaceId
    });

    // POST request.
    final Response response = await dio.post(url, data: encodedJson);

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

  // get google integrations from workspace
  Future<UsersResponse<List>> getGoogleIntegrations({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().googleIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(url,
          options: Options(headers: _headers as Map<String, dynamic>));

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

  // get google calendars
  Future<UsersResponse<List>> getGoogleCalendars({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().googleIntegrationPath}$integrationId/${BoldcastUrls().calendarsIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(url,
          options: Options(headers: _headers as Map<String, dynamic>));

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

  // get google drives
  Future<UsersResponse<List>> getGoogleDrives({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().googleIntegrationPath}$integrationId/${BoldcastUrls().drivesIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(url,
          options: Options(headers: _headers as Map<String, dynamic>));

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
}
