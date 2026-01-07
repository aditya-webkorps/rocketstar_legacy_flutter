import 'dart:io';
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Accounts {
  final http.Client client;
  final Dio dio;

  /// Accounts API default constructor.
  Accounts({required this.client, required this.dio});

  Future<UsersResponse<List>> getAccounts() async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // GET request.
    final Response res = await dio.get(BoldcastUrls().accountsUrl);

    // Get data
    Map? data;
    if (res.data is Map) data = res.data;

    bool success = false;

    if (data?['success'] is bool) success = data?['success'];

    // If resonse status is true.
    if (success && data?['message'] != null) {
      // Get data.
      receivedData = data?['message'];
    }
    // If resonse status is true.
    else if (!success && data?['message'] != null) {
      // Get data.
      error = CloudError(message: data?['message'], code: '${res.statusCode}');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> getAccountWithId({required num id}) async {
    Map? receivedData;

    // Error object.
    CloudError? error;
    try {
      // GET request.
      final Response res = await dio.get('${BoldcastUrls().accountsUrl}$id/');

      // Get parsed josn..
      Map data = res.data;

      // If resonse status is true.
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getAccountUsers({required num? id}) async {
    List? receivedData;

    // Error object.
    CloudError? error;
    try {
      // GET request.
      final Response res = await dio.get(
        '${BoldcastUrls().accountsUrl}$id${BoldcastUrls().users}',
      );

      // Get parsed json.
      Map data = res.data;

      // If resonse status is true.
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      } else {
        // Get error message.
        error = CloudError(message: data['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> getBillingInfo({
    required int accountId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;
    try {
      // GET request.
      final Response res = await dio.get(
          '${BoldcastUrls().accountsUrl}$accountId${BoldcastUrls().billing}/');

      // Get parsed json.
      Map? data = res.data;

      // If resonse status is true.
      if (data?['success'] ?? false) {
        // Get data.
        receivedData = data?['message'];
      } else {
        // Get error message.
        error = CloudError(message: data?['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> updateAccount({
    required num? accountId,
    required Map<String, String> data,
  }) async {
    // Received data.
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Get url.
    String url = '${BoldcastUrls().accountsUrl}$accountId/';

    try {
      // PUT request.
      final Response res = await dio.put(
        url,
        data: json.encode(data),
      );

      // Get parsed json.
      Map decodedJson = res.data;

      // If response is true.
      if (decodedJson['success']) {
        // Get data.
        receivedData = decodedJson['message'];
      } else if (!decodedJson['success']) {
        // Get data.
        error = CloudError(message: decodedJson['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> updateAccountLogo({
    required num? accountId,
    required File file,
  }) async {
    // Received data.
    bool imageHasBeenUpdeted = false;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().accountsUrl}$accountId${BoldcastUrls().logo}';

    try {
      final Uri uri = Uri.parse(url);

      final http.MultipartRequest request = http.MultipartRequest("POST", uri);

      final http.MultipartFile multipartFile =
          await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: MediaType('image', 'png'),
      );

      request.files.add(multipartFile);
      request.headers.addAll({
        'Authorization': ApiHeaders.authorization,
        'Content-type': 'multipart/form-data'
      });

      await request.send();
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }

    return UsersResponse(error: error, response: imageHasBeenUpdeted);
  }
}
