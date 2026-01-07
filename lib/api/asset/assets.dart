import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// import 'package:image_gallery_saver/image_gallery_saver.dart'; // Temporarily disabled due to Registrar issues

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/cloud_error.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:path_provider/path_provider.dart';

/// Initialized and used inside BoldCastAPI class.
/// Does the API requests for User related endpoints
class Assets {
  final http.Client client;
  final Dio dio;

  /// Users API default constructor.
  Assets({required this.client, required this.dio});

  Future<void> downloadFile({
    required String url,
    required String fileName,
  }) async {
    Directory? saveDirectory;
    if (Platform.isAndroid) {
      saveDirectory = await getExternalStorageDirectory();
    } else if (Platform.isIOS) {
      saveDirectory = await getApplicationDocumentsDirectory();
    }

    bool? _exists = await saveDirectory?.exists();
    _exists ??= false;

    if (_exists) {
      String fullPath = '${saveDirectory?.path}/$fileName';
      if (Platform.isAndroid)
        fullPath = '/storage/emulated/0/Download/$fileName';

      final Response response = await dio.download(url, fullPath);

      if (response.statusCode == HttpStatus.ok && Platform.isIOS) {
        // ImageGallerySaver temporarily disabled due to plugin compatibility issues
        // TODO: Re-enable when image_gallery_saver plugin is updated or alternative is found
        // ImageGallerySaver.saveFile(
        //   fullPath,
        //   isReturnPathOfIOS: true,
        // );
      }
    }
  }

  Future<UsersResponse<List>> getFolders({
    required int workspaceId,
  }) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // GET request.
    final Response res = await dio
        .get('${BoldcastUrls().assetsFolderUrl}?workspaceId=$workspaceId');

    // Decode json.
    Map? data;

    if (res.data is Map) data = res.data;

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

  Future<UsersResponse<Map>> addFolder({
    required String folderName,
    required int? parentId,
  }) async {
    Map? receivedData;

    // Error object.
    CloudError? error;

    final Map folderInfo = {
      "folderName": folderName,
      "parentId": parentId,
    };

    // POST request.
    final Response res = await dio.post(
      '${BoldcastUrls().assetsFolderUrl}',
      data: json.encode(folderInfo),
    );

    // Decode json.
    Map? data = res.data;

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

  Future<UsersResponse<bool>> deleteAsset({
    required String fileId,
  }) async {
    bool? assetWasDeleted = false;

    // Error object.
    CloudError? error;

    // DELETE request.
    final Response res = await dio.delete(
      '${BoldcastUrls().assetsFilesUrl}$fileId/',
    );

    // Decode json.
    Map parsedJson = res.data;

    assetWasDeleted = parsedJson['success'];
    if (!assetWasDeleted!) {
      error = CloudError(message: parsedJson['message']);
    }

    return UsersResponse(error: error, response: assetWasDeleted);
  }

  Future<UsersResponse<bool>> deleteAssets({
    required List<int?> files,
  }) async {
    bool? assetWasDeleted = false;

    // Error object.
    CloudError? error;

    // DELETE request.
    final Response res = await dio.request(
      '${BoldcastUrls().assetsFilesUrl}',
      options: Options(method: 'DELETE'),
      data: json.encode({'items': files}),
    );

    // Decode json.
    Map? parsedJson;
    if (res.data is Map) parsedJson = res.data;

    assetWasDeleted = parsedJson?['success'];
    if (!assetWasDeleted!) {
      error = CloudError(message: parsedJson?['message']);
    }

    return UsersResponse(error: error, response: assetWasDeleted);
  }

  Future<UsersResponse<bool>> updateFolders({
    required List<int?> files,
    int? parentFolderId,
  }) async {
    bool? assetWasUpdated = false;

    // Error object.
    CloudError? error;

    final Map _data = {'folderIds': files};

    if (parentFolderId != null) _data['parentFolderId'] = parentFolderId;

    // Put request.
    final Response res = await dio.patch(
      '${BoldcastUrls().assetsFolderUrl}',
      data: json.encode(_data),
    );

    // Decoded json.
    Map? parsedJson;

    if (res.data is Map) parsedJson = res.data;

    assetWasUpdated = parsedJson?['success'] ?? false;

    if (!assetWasUpdated!) {
      error = CloudError(message: parsedJson?['message']);
    }

    return UsersResponse(error: error, response: assetWasUpdated);
  }

  Future<UsersResponse<bool>> updateFiles({
    required List<int?> files,
    int? parentFolderId,
  }) async {
    bool? assetWasUpdated = false;

    // Error object.
    CloudError? error;

    final Map _data = {'fileIds': files};

    if (parentFolderId != null) _data['parentFolderId'] = parentFolderId;

    // Put request.
    final Response res = await dio.patch(
      '${BoldcastUrls().assetsFilesUrl}',
      data: json.encode(_data),
    );

    // Decoded json.
    Map? parsedJson;

    if (res.data is Map) parsedJson = res.data;

    assetWasUpdated = parsedJson?['success'] ?? false;
    if (!assetWasUpdated!) {
      error = CloudError(message: parsedJson?['message']);
    }

    return UsersResponse(error: error, response: assetWasUpdated);
  }

  Future<UsersResponse<bool>> updateFolder({
    required String folderId,
    int? parentFolderId,
    String? name,
  }) async {
    bool? assetWasUpdated = false;

    // Error object.
    CloudError? error;

    Map _data = {};
    if (name != null) _data['folderName'] = name;
    if (parentFolderId != null) _data['parentFolderId'] = parentFolderId;

    // Put request.
    final Response res = await dio.put(
      '${BoldcastUrls().assetsFolderUrl}$folderId/',
      data: json.encode(_data),
    );

    // Decoded json.
    Map? parsedJson;

    if (res.data is Map) parsedJson = res.data;

    assetWasUpdated = parsedJson?['success'] ?? false;
    if (!assetWasUpdated!) {
      error = CloudError(message: parsedJson?['message']);
    }

    return UsersResponse(error: error, response: assetWasUpdated);
  }

  Future<UsersResponse<bool>> updateFile({
    required String fileId,
    int? parentFolderId,
    String? name,
  }) async {
    bool? assetWasUpdated = false;

    // Error object.
    CloudError? error;

    Map _data = {};
    if (name != null) _data['fileName'] = name;
    if (parentFolderId != null) _data['parentFolderId'] = parentFolderId;

    // Put request.
    final Response res = await dio.put(
      '${BoldcastUrls().assetsFilesUrl}$fileId/',
      data: json.encode(_data),
    );

    // Decoded json.
    Map? parsedJson;

    if (res.data is Map) parsedJson = res.data;

    assetWasUpdated = parsedJson?['success'] ?? false;
    if (!assetWasUpdated!) {
      error = CloudError(message: parsedJson?['message']);
    }

    return UsersResponse(error: error, response: assetWasUpdated);
  }

  Future<UsersResponse<bool>> deleteFolder({
    required String folderId,
  }) async {
    bool? folderWasDeleted = false;

    // Error object.
    CloudError? error;

    // GET request.
    final Response res = await dio.delete(
      '${BoldcastUrls().assetsFolderUrl}$folderId/',
    );

    // Decode json.
    Map data = res.data;

    folderWasDeleted = data['success'];
    if (!folderWasDeleted!) {
      error = CloudError(message: data['message']);
    }

    return UsersResponse(error: error, response: folderWasDeleted);
  }

  Future<UsersResponse<Map>> getUploadedFileMetadataFromFilestack({
    required String handle,
    required String? policy,
    required String? signature,
  }) async {
    Map? data;

    // Error object.
    CloudError? error;
    try {
      // Get url
      final String url =
          "https://www.filestackapi.com/api/file/$handle/metadata?policy=$policy&signature=$signature";

      // GET request.
      final Response res = await dio.get(url);

      // Decode json.
      data = res.data;
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }
    return UsersResponse(error: error, response: data);
  }

  Future<UsersResponse<List>> getFiles({required int workspaceId}) async {
    List? receivedData;

    // Error object.
    CloudError? error;

    // GET request.
    final Response res = await dio.get(
      '${BoldcastUrls().assetsFilesUrl}?workspaceId=$workspaceId',
    );

    // Decode json.
    Map? data = res.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      } else if (!data['success']) {
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<UsersResponse<bool>> addAsset({required Map? fileInfo}) async {
    bool? uploaded = false;

    // Error object.
    CloudError? error;
    try {
      // POST request.
      final Response res = await dio.post(
        '${BoldcastUrls().assetsFilesUrl}',
        data: json.encode(fileInfo),
      );

      // Get decoded json.
      Map data = res.data;

      // If resonse status is true.
      if (data['success']) {
        // Get data.
        uploaded = data['success'];
      }
      // If resonse status is false.
      else {
        error = CloudError(message: data['message']);
      }
    } catch (e) {
      debugPrint(e.toString());
      // Get error.
      error = CloudError(message: '$e');
    }
    return UsersResponse(error: error, response: uploaded);
  }

  Future<UsersResponse<Map>> getSecurity({required int workspaceId}) async {
    final String _url =
        '${BoldcastUrls().assetsSecurityUrl}?workspaceId=$workspaceId';

    Map? receivedData;
    CloudError? error;
    final Response response = await dio.get(_url);

    // Get decoded json.
    Map? data = response.data;

    // If resonse status is true.
    if (data != null) {
      if (data['success']) {
        // Get data.
        receivedData = data['message'];
      } else if (!data['success']) {
        // Get data.
        error = CloudError(message: data['message']);
      }
    }

    return UsersResponse(error: error, response: receivedData);
  }

  Future<Uint8List?> getAssetInBytes({required String fileId}) async {
    Uint8List? uintList;
    final String url =
        '${BoldcastUrls().assetsFilesUrl}$fileId${BoldcastUrls().download}';

    http.Response res = await client.get(
      Uri(path: url),
      headers: {'Authorization': ApiHeaders.authorization},
    );

    if (res.statusCode == HttpStatus.ok) {
      uintList = res.bodyBytes;
    }
    return uintList;
  }
}
