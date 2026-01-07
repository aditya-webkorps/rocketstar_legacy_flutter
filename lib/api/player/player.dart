import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Player {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Player({required this.client, required this.dio});

  Future<UsersResponse<bool>> clearVirtualDeviceSession({
    required String? virtualDeviceKey,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url =
        '${BoldcastUrls().playerDeviceUrl}$virtualDeviceKey${BoldcastUrls().clear}';

    // POST request.
    await dio.post(
      _url,
      data: json.encode({}),
    );

    return UsersResponse(error: error, response: receivedStatus);
  }

  Future<UsersResponse<List>> getPlayerStatusByWorkspaceId({
    required String? workspaceId,
  }) async {
    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url =
        '${BoldcastUrls().workspacesUrl}$workspaceId${BoldcastUrls().playerStatusEndpoint}';

    // Get request.
    final Response _response = await dio.get(_url);

    List _data = [];
    if (_response.data['success'] && _response.data['message'] is List) {
      _data = _response.data['message'];
    } else if (_response.data['message'] is String) {
      error = CloudError(message: _response.data['message']);
    }

    return UsersResponse(error: error, response: _data);
  }
}
