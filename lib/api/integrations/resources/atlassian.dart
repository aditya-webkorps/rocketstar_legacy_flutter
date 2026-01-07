import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';

class AtlassianResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// AtlassianResourcesAPI API  default constructor.
  AtlassianResourcesAPI({required this.client, required this.dio});

  // Get Atlassian domains.
  Future<UsersResponse<List>> getAtlassianDomains({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().domainsIntegrationPath}';

    // GET request.
    final Response res = await dio.get(url);

    // Decode json.
    Map? decodedJson;

    if (res.data is Map) decodedJson = res.data;

    // If request status is true.
    if (decodedJson?['success'] ?? false) {
      // Get data.
      data = decodedJson?['message'];
    } else if (!(decodedJson?['success'] ?? true)) {
      // Get data.
      error = CloudError(message: decodedJson?['message']);
    }

    return UsersResponse(error: error, response: data);
  }

  // Get Atlassian projects.
  Future<UsersResponse<List>> getAtlassianProjects({
    required int? integrationId,
    required String domain,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().projectsIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(
        url,
        options: Options(headers: _headers as Map<String, dynamic>),
        queryParameters: {'domain': domain},
      );

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success'] ?? false) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!(decodedJson?['success'] ?? true)) {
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

  // Get Atlassian statuses.
  Future<UsersResponse<List>> getAtlassianStatuses({
    required int? integrationId,
    required String domain,
    required String projectId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().statusesIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(
        url,
        options: Options(headers: _headers as Map<String, dynamic>),
        queryParameters: {
          'domain': domain,
          'projectId': projectId,
        },
      );

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success'] ?? false) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!(decodedJson?['success'] ?? true)) {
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

  // Get Atlassian types.
  Future<UsersResponse<List>> getAtlassianTypes({
    required int? integrationId,
    required String domain,
    required String projectId,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().typesIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(
        url,
        options: Options(headers: _headers as Map<String, dynamic>),
        queryParameters: {
          'domain': domain,
          'projectId': projectId,
        },
      );

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success'] ?? false) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!(decodedJson?['success'] ?? true)) {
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

  // Get Atlassian Pages.
  Future<UsersResponse<List>> getAtlassianPages({
    required int? integrationId,
    required String domain,
    required String spaceKey,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().pagesIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(
        url,
        options: Options(headers: _headers as Map<String, dynamic>),
        queryParameters: {
          'domain': domain,
          'spaceKey': spaceKey,
        },
      );

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success'] ?? false) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!(decodedJson?['success'] ?? true)) {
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

  // Get Atlassian Spaces.
  Future<UsersResponse<List>> getAtlassianSpaces({
    required int? integrationId,
    required String domain,
  }) async {
    List? data;
    CloudError? error;

    try {
      String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().atlassianIntegrationPath}$integrationId/${BoldcastUrls().spacesIntegrationPath}';

      // Add header.
      Map _headers = dio.options.headers;
      _headers["Authorization"] = ApiHeaders.authorization;

      // GET request.
      Response res = await dio.get(
        url,
        options: Options(headers: _headers as Map<String, dynamic>),
        queryParameters: {'domain': domain},
      );

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success'] ?? false) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!(decodedJson?['success'] ?? true)) {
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
}
