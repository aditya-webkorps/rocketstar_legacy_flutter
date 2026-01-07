import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/model/slide.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Slides {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Slides({required this.client, required this.dio});

  Future<UsersResponse<Map>> addSlide({
    required int? playlistId,
    required int? slideTypeId,
    required int? durationInSeconds,
    required String slideName,
    required Map<String, Map>? properties,
    List<String>? tags = const [],
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().slides}';

    final String encodedJson = json.encode({
      "playlistId": playlistId,
      "slide": {
        "slideName": slideName,
        "slideType": {"id": slideTypeId},
        "properties": properties,
        "durationInSeconds": durationInSeconds,
        "tags": tags
      }
    });

    // POST request.
    final Response response = await dio.post(_url, data: encodedJson);

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success'] ?? false) {
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!(data['success'] ?? true)) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map?>?> updateSlide({
    required int? playlistId,
    required int? slideTypeId,
    required int? durationInSeconds,
    required Slide slide,
    required String? slideName,
    Map<String, Map>? properties,
    int? disabledTimestamp,
    int? enabledTimestamp,
    List<String>? tags = const [],
    List schedules = const [],
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().slides}${slide.id}/';

    final String encodedJson = json.encode({
      "disabledTimestamp": disabledTimestamp,
      "enabledTimestamp": enabledTimestamp,
      "durationInSeconds": durationInSeconds,
      "slideName": slideName,
      "properties": properties,
      "schedules": schedules,
    });

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: encodedJson,
    );

    // Get decoded json.
    Map? data;
    if (response.data is Map) data = response.data;

    // If resonse status is true.
    if (data?['success'] ?? false) {
      receivedData = data?['message'];
    }
    // If resonse status is false.
    else if (!(data?['success'] ?? true)) {
      // Get error.
      error = CloudError(message: data?['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> deleteSlide({
    required int? slideId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // DELETE request.
    final Response response =
        await dio.delete('${BoldcastUrls().slides}$slideId/');

    // Decode json.
    Map data = response.data;

    status = data['success'];

    if (!status! && data['message'] != null) {
      // Get data.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> deleteSlideError({
    required int? slideId,
    required int? errorId,
  }) async {
    bool? status = false;

    // Error object.
    CloudError? error;

    // Get url.
    final String url =
        '${BoldcastUrls().slides}$slideId${BoldcastUrls().error}$errorId/';

    // DELETE request.
    final Response response = await dio.delete(url);

    // Decode json.
    Map data = response.data;

    status = data['success'];

    if (!status! && data['message'] != null) {
      // Get data.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<bool>> reorderSlides({
    required List<Map<String, int?>>? reorderedData,
  }) async {
    bool? receivedStatus;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().slides}${BoldcastUrls().orders}';

    // PUT request.
    final Response response = await dio.put(
      _url,
      data: json.encode({"slides": reorderedData}),
    );

    // Get decoded json.
    Map data = response.data;

    receivedStatus = data['success'] ?? false;

    // If resonse status is false.
    if (!(data['success'] ?? true)) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedStatus);
  }

  Future<UsersResponse<bool>> setSlideTags({
    required List<String>? tags,
    required String slideId,
  }) async {
    bool? status;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url =
        '${BoldcastUrls().slides}$slideId/${BoldcastUrls().tags}';

    // POST request.
    final Response response = await dio.post(
      _url,
      data: json.encode({"tags": tags}),
    );

    // Get decoded json.
    Map data = response.data;

    status = data['success'] ?? false;

    // If resonse status is false.
    if (!status!) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: status);
  }

  Future<UsersResponse<List>> getSlideTypes() async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().slides}${BoldcastUrls().types}';

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success'] ?? false) {
      // Get error.
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!(data['success'] ?? true)) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<List>> getSlide({
    required String slideId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // Slide order's url.
    final String _url = '${BoldcastUrls().slides}$slideId/';

    // GET request.
    final Response response = await dio.get(_url);

    // Get decoded json.
    Map data = response.data;

    // If resonse status is true.
    if (data['success'] ?? false) {
      // Get error.
      receivedData = data['message'];
    }
    // If resonse status is false.
    else if (!(data['success'] ?? true)) {
      // Get error.
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<Map>> copySlide({
    required int? slideId,
    required int? playlistId,
    required String? slideName,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final String encodedJson = json.encode({
      "playlistId": playlistId,
      "slideName": slideName,
    });

    final String url =
        '${BoldcastUrls().slides}$slideId/${BoldcastUrls().copy}';

    // POST request.
    final Response response = await dio.post(url, data: encodedJson);

    // Get decoded json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success'] ?? false) {
        // Get data.
        receivedData = data['message'];
      }
      if (!(data['success'] ?? true)) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }
}
