import 'package:flutter/foundation.dart' show debugPrint;

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

class TwitterResourcesAPI {
  final http.Client client;
  final Dio dio;

  /// TwitterRecsourcesAPI API default constructor.
  TwitterResourcesAPI({required this.client, required this.dio});
  // get twitter integrations from workspace
  Future<UsersResponse<List>> getTwitterIntegrations({
    required int workspaceId,
  }) async {
    List? data;
    CloudError? error;

    try {
      final String url =
          '${BoldcastUrls().integrationsUrl}${BoldcastUrls().twitterIntegrationPath}';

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
}
