import 'dart:convert';

import 'package:boldcast_v3/api/integrations/resources/asana.dart';
import 'package:boldcast_v3/api/integrations/resources/atlassian.dart';
import 'package:boldcast_v3/api/integrations/resources/aws.dart';
import 'package:boldcast_v3/api/integrations/resources/facebook.dart';
import 'package:boldcast_v3/api/integrations/resources/google.dart';
import 'package:boldcast_v3/api/integrations/resources/grafana.dart';
import 'package:boldcast_v3/api/integrations/resources/office.dart';
import 'package:boldcast_v3/api/integrations/resources/powerBi.dart';
import 'package:boldcast_v3/api/integrations/resources/salesforce.dart';
import 'package:boldcast_v3/api/integrations/resources/secureWebsite.dart';
import 'package:boldcast_v3/api/integrations/resources/slack.dart';
import 'package:boldcast_v3/api/integrations/resources/ssrs.dart';
import 'package:boldcast_v3/api/integrations/resources/tableau.dart';
import 'package:boldcast_v3/api/integrations/resources/teams.dart';
import 'package:boldcast_v3/api/integrations/resources/trello.dart';
import 'package:boldcast_v3/api/integrations/resources/twitter.dart';
import 'package:flutter/foundation.dart';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Integrations {
  final http.Client client;
  final Dio dio;
  final TwitterResourcesAPI twitter;
  final TableauResourcesAPI tableau;
  final SecureWebsiteResourcesAPI secureWebsite;
  final PowerBiResourcesAPI powerBi;
  final OfficeResourcesAPI office;
  final GrafanaResourcesAPI grafana;
  final GoogleResourcesAPI google;
  final AWSResourcesAPI aws;
  final SSRSResourcesAPI ssrs;
  final SalesforceResourcesAPI salesforce;
  final TrelloResourcesAPI trello;
  final AsanaResourcesAPI asana;
  final AtlassianResourcesAPI atlassian;
  final TeamsResourcesAPI teams;
  final SlackResourcesAPI slack;
  final FacebookResourcesAPI facebook;

  /// Users API default constructor.
  Integrations({required this.client, required this.dio})
      : twitter = TwitterResourcesAPI(client: client, dio: dio),
        tableau = TableauResourcesAPI(client: client, dio: dio),
        secureWebsite = SecureWebsiteResourcesAPI(client: client, dio: dio),
        powerBi = PowerBiResourcesAPI(client: client, dio: dio),
        office = OfficeResourcesAPI(client: client, dio: dio),
        grafana = GrafanaResourcesAPI(client: client, dio: dio),
        google = GoogleResourcesAPI(client: client, dio: dio),
        ssrs = SSRSResourcesAPI(client: client, dio: dio),
        trello = TrelloResourcesAPI(client: client, dio: dio),
        salesforce = SalesforceResourcesAPI(client: client, dio: dio),
        asana = AsanaResourcesAPI(client: client, dio: dio),
        atlassian = AtlassianResourcesAPI(client: client, dio: dio),
        slack = SlackResourcesAPI(client: client, dio: dio),
        teams = TeamsResourcesAPI(client: client, dio: dio),
        facebook = FacebookResourcesAPI(client: client, dio: dio),
        aws = AWSResourcesAPI(client: client, dio: dio);

  ///
  /// Function for creating dynamic integration type.
  ///
  Future<UsersResponse<Map>> createIntegrationType({
    required Map data,
    required String integrationType,
  }) async {
    bool? status = false;
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url =
        '${BoldcastUrls().integrationsUrl}${BoldcastUrls().client}$integrationType/';

    final String encodedJson = json.encode(data);

    // POST request.
    final Response response = await dio.post(url, data: encodedJson);

    // Get decoded json.
    Map _data = response.data;

    status = _data['success'];
    if (status!) {
      // Get data.
      receivedData = _data['message'];
    } else if (!status) {
      // Get error message.
      error = CloudError(message: _data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  ///
  /// Function for creating dynamic integration type.
  ///
  Future<UsersResponse<Map>> updateIntegrationType({
    required Map data,
    required String integrationType,
    required int? integrationId,
  }) async {
    bool? status = false;
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().integrationsUrl}$integrationId/';

    final String encodedJson = json.encode(data);

    // POST request.
    final Response response = await dio.put(url, data: encodedJson);

    // Get decoded json.
    Map? _data;
    if (response.data is Map) _data = response.data;

    status = _data?['success'];
    if (status!) {
      // Get data.
      receivedData = _data?['message'];
    } else if (!status) {
      // Get error message.
      error = CloudError(message: _data?['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  ///
  /// Get workspace integrations
  ///
  Future<UsersResponse<List>> getWorkspaceIntegrations({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}?workspaceId=$workspaceId';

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

  ///
  /// Get integration Folders by selected endpoint.
  ///
  Future<UsersResponse<List>> getIntegrationFolders({
    required String endpoint,
    required Map<String, dynamic> parameters,
  }) async {
    List? data;
    CloudError? error;

    final String url = '${BoldcastUrls().baseUrl}$endpoint';

    // GET request.
    final Response res = await dio.get(
      url,
      queryParameters: parameters,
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

    return UsersResponse(error: error, response: data);
  }

  ///
  /// Get workspace integration types
  ///
  Future<UsersResponse<List>> getIntegrationTypes({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationTypesUrl}?workspaceId=$workspaceId';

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
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }
    return UsersResponse(error: error, response: data);
  }

  // get integration by id
  Future<UsersResponse<Map>> getWorkspaceIntegration({
    required int? integrationId,
  }) async {
    Map? data;
    CloudError? error;

    try {
      final String url = '${BoldcastUrls().integrationsUrl}$integrationId/';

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

  // update integration
  Future<UsersResponse<Map>> updateWorkspaceIntegration({
    required int? integrationId,
    required String? clientId,
    required String? clientSecret,
    required int? expiresAt,
  }) async {
    Map? receivedData;

    CloudError? error;

    final String encodedJson = json.encode({
      'clientId': clientId,
      'clientSecret': clientSecret,
      'expiresAt': expiresAt
    });

    final String url = '${BoldcastUrls().integrationsUrl}$integrationId/';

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

  // delete integration
  Future<UsersResponse<bool>> deleteWorkspaceIntegration({
    required int? integrationId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    final String url = '${BoldcastUrls().integrationsUrl}$integrationId/';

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

  // Get AmazonQuickSight dashboards.
  Future<UsersResponse<List>> getIntegrationDetailsById({
    // required int? integrationId,
    required String url,
  }) async {
    List? data;
    CloudError? error;

    // GET request.
    final Response res = await dio.get('${BoldcastUrls().baseUrl}$url');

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
