import 'package:flutter/foundation.dart' show debugPrint;

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';

class OfficeResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// OfficeRecsourcesAPI API default constructor.
  OfficeResourcesAPI({required this.client, required this.dio});

  // get office integrations from workspace
  Future<UsersResponse<List>> getOfficeIntegrations({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().officeIntegrationPath}';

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

  // get office calendars
  Future<UsersResponse<List>> getOfficeCalendars({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().officeIntegrationPath}$integrationId/${BoldcastUrls().calendarsIntegrationPath}';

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

  // get office drives
  Future<UsersResponse<List>> getOfficeDrives({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().officeIntegrationPath}$integrationId/${BoldcastUrls().drivesIntegrationPath}';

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

  // get office sharepoint sites
  Future<UsersResponse<List>> getOfficeSites({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().officeIntegrationPath}$integrationId/${BoldcastUrls().sitesIntegrationPath}';

    // Add header.
    Map _headers = dio.options.headers;
    _headers["Authorization"] = ApiHeaders.authorization;

    // GET request.
    Response res = await dio.get(
      url,
      options: Options(headers: _headers as Map<String, dynamic>),
    );

    // Decode json.
    Map? decodedJson;
    if (res.data is Map) decodedJson = res.data;

    // If request status is true.
    if (decodedJson?['success']) {
      // Get data.
      data = decodedJson?['message'];
    } else if (!(decodedJson?['success'] ?? true)) {
      // Get data.
      error = CloudError(message: decodedJson?['message']);
    }

    return UsersResponse(error: error, response: data);
  }

  // get office sharepoint site drives
  Future<UsersResponse<List>> getOfficeSiteDrives({
    required int? integrationId,
    required String? siteId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().officeIntegrationPath}$integrationId/${BoldcastUrls().siteDrivesIntegrationPath}?siteId=$siteId';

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
