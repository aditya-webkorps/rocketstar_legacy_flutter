import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

class GrafanaResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// GrafanaRecsourcesAPI API default constructor.
  GrafanaResourcesAPI({required this.client, required this.dio});

  // create grafana integration
  Future<UsersResponse<Map>> createGrafanaIntegration({
    required String name,
    required String clientDomain,
    required String clientId,
    required String clientSecret,
    required int expiresAt,
    required int workspaceId,
  }) async {
    bool? status = false;
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().grafanaIntegrationPath}';

    final String encodedJson = json.encode({
      "name": name,
      "clientDomain": clientDomain,
      "clientId": clientId,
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

  // get grafana dashboards
  Future<UsersResponse<List>> getGrafanaDashboards({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().grafanaIntegrationPath}$integrationId/${BoldcastUrls().dashboardsIntegrationPath}';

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

    return UsersResponse(error: error, response: data);
  }
}
