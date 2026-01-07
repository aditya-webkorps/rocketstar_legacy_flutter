import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';

class TeamsResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// TeamsRecsourcesAPI API default constructor.
  TeamsResourcesAPI({required this.client, required this.dio});

  // Get Teams.
  Future<UsersResponse<List>> getTeams({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().teamsIntegrationPath}$integrationId/${BoldcastUrls().teamsIntegrationPath}';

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

  // Get Team's channels.
  Future<UsersResponse<List>> getTeamChannels({
    required int? integrationId,
    required String teamId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().teamsIntegrationPath}$integrationId/${BoldcastUrls().channelsIntegrationPath}';

      // GET request.
      final Response res = await dio.get(
        url,
        queryParameters: {'teamId': teamId},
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
