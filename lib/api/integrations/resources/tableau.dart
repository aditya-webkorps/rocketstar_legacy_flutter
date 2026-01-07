import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

class TableauResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// TableauRecsourcesAPI API default constructor.
  TableauResourcesAPI({required this.client, required this.dio});

  // create tableau integration
  Future<UsersResponse<Map>> createTableauIntegration({
    required String name,
    required String clientDomain,
    required String clientId,
    required String clientSecret,
    required String integrationType,
    required int expiresAt,
    required int workspaceId,
  }) async {
    bool? status = false;
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().client}$integrationType/';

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

  // Get Trello dashboards
  Future<UsersResponse<List>> getTableauWorkbooks({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().tableauIntegrationPath}$integrationId/${BoldcastUrls().workbooksIntegrationPath}';

    // GET request.
    Response res = await dio.get(url);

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
}
