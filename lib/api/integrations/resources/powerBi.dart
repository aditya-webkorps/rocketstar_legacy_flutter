import 'package:flutter/foundation.dart' show debugPrint;
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

class PowerBiResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// PowerBiRecsourcesAPI API default constructor.
  PowerBiResourcesAPI({required this.client, required this.dio});

  // get powerbi integrations from workspace
  Future<UsersResponse<List>> getPowerBIIntegrations({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().powerbiIntegrationPath}';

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

  // get powerbi reports
  Future<UsersResponse<List>> getPowerBIReports({
    required int? integrationId,
    required String? workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().powerbiIntegrationPath}$integrationId/${BoldcastUrls().reportsIntegrationPath}?workspaceId=$workspaceId';

      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      Map? decodedJson;
      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success']) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!decodedJson?['success']) {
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

  // get powerbi dashboards
  Future<UsersResponse<List>> getPowerBIDashboards({
    required int? integrationId,
    required String? workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().powerbiIntegrationPath}$integrationId/${BoldcastUrls().dashboardsIntegrationPath}?workspaceId=$workspaceId';

      // GET request.
      final Response res = await dio.get(url);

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
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }
    return UsersResponse(error: error, response: data);
  }

  // get powerbi tiles
  Future<UsersResponse<List>> getPowerBITiles({
    required int? integrationId,
    required String? workspaceId,
    required String? dashboardId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().powerbiIntegrationPath}$integrationId/${BoldcastUrls().tilesIntegrationPath}?workspaceId=$workspaceId&dashboardId=$dashboardId';

      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      Map? decodedJson;

      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success']) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!decodedJson?['success']) {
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

  // get powerbi workspaces
  Future<UsersResponse<List>> getPowerBIWorkspaces({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().powerbiIntegrationPath}$integrationId/${BoldcastUrls().workspacesIntegrationPath}';

      // GET request.
      Response res = await dio.get(url);

      // Decode json.
      Map? decodedJson;
      if (res.data is Map) decodedJson = res.data;

      // If request status is true.
      if (decodedJson?['success']) {
        // Get data.
        data = decodedJson?['message'];
      } else if (!decodedJson?['success']) {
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
