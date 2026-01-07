import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';

class FacebookResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// Facebook API default constructor.
  FacebookResourcesAPI({required this.client, required this.dio});

  // Get AmazonQuickSight groups.
  Future<UsersResponse<List>> getFacebookGroups({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().facebookIntegrationPath}$integrationId/${BoldcastUrls().groupsIntegrationPath}';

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

  // Get Facebook pages.
  Future<UsersResponse<List>> getFacebookPages({
    required int? integrationId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().facebookIntegrationPath}$integrationId/${BoldcastUrls().pagesIntegrationPath}';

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
}
