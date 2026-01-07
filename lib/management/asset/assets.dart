import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/asset_folder.dart';

class Assets {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  // Folders Stream.
  final BehaviorSubject<List<AssetFolder?>?> foldersStream =
      BehaviorSubject<List<AssetFolder?>?>();

  // Files Stream.
  final BehaviorSubject<List<AssetFile?>?> filesStream =
      BehaviorSubject<List<AssetFile?>?>();

  final BehaviorSubject assetsNeedRebuild = BehaviorSubject();

  // Root folder getter.
  AssetFolder? get rootFolder => _rootFolder;

  // Current folders getter.
  List<AssetFolder?>? get currentFolders => _currentFolders;

  // Current files getter.
  List<AssetFile?>? get currentFiles => _currentFiles;

  // Root folder.
  AssetFolder? _rootFolder;

  // Current folders list.
  List<AssetFolder?> _currentFolders = [];

  // Current files list.
  List<AssetFile?> _currentFiles = [];

  // Assets stack.
  List<AssetFolder?> foldersStack = [];

  ///
  /// changeRootFolder called when user pressed folder.
  /// Function gets selected folder and trying find nested
  /// folders and files into this.
  ///
  void changeRootFolder(AssetFolder? selectedFolder) {
    // If user selected folder is exists.
    if (selectedFolder != null) {
      // Change root folder.
      _rootFolder = selectedFolder;
    } else {
      // Find root folder.
      foldersStream.value?.firstWhere((AssetFolder? folder) {
        if (folder?.id == _rootFolder?.parentFolder?.id) {
          // Change root folder.
          _rootFolder = folder;

          return true;
        }
        return false;
      });
    }

    if (selectedFolder != null)
      foldersStack.add(selectedFolder);
    else
      foldersStack.removeLast();

    //  Get nested folders into root folder.
    List<AssetFolder?> _folders =
        foldersStream.value!.where((AssetFolder? _folder) {
      // If folder parent is root folder.
      if (_folder?.parentFolder?.id == rootFolder!.id) {
        return true;
      }
      return false;
    }).toList();

    // Change current folders.
    _currentFolders = _folders;

    //  Get files into root folder.
    List<AssetFile?> _files = filesStream.value!.where((AssetFile? _file) {
      // If file's parent is root folder.
      if (_file?.parentFolder?.id == rootFolder!.id) {
        return true;
      }
      return false;
    }).toList();

    // Change current files.
    _currentFiles = _files;
  }

  Future<List<AssetFolder?>?> getFolders({
    bool firstAddAnEmptyStream = true,
  }) async {
    // If adding empty stream is enable.
    if (firstAddAnEmptyStream) {
      // Add empty stream.
      foldersStream.sink.add(null);
    }
    // Emptying corrent folders.
    _currentFolders = [];

    // Get workspace id.
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    // If workspace id exists.
    if (workspaceId == null) {
      // Show dialog.
      // Dialogs().showMainDialog(content: Text('No selected workspace.'));
      return _currentFolders;
    }

    // Get folders list.
    UsersResponse<List> response =
        await _boldCastAPI.assets.getFolders(workspaceId: workspaceId);

    // folders list.
    List<AssetFolder> folders = [];

    // Id receivet data is not null/
    if (response.response != null) {
      response.response?.forEach((folder) {
        // Parse folder data to model.
        AssetFolder _folder = AssetFolder.fromMap(folder);

        if (_folder.parentFolder?.id == null && _rootFolder == null) {
          // Ger root folder.
          _rootFolder = _folder;
        } else {
          if (_rootFolder!.id == _folder.parentFolder?.id) {
            // Add to folders.
            _currentFolders.add(_folder);
          }
        }
        folders.add(_folder);
      });

      // Received folders add to stream
      foldersStream.sink.add(folders);
    }
    // _currentFolders = folders;

    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return folders;
  }

  void dispose() {
    _rootFolder = null;
    _currentFolders = [];
    _currentFiles = [];
    foldersStack = [];
    filesStream.sink.add(_currentFiles);
    foldersStream.sink.add(_currentFolders);
  }

  void emptyingRootFolder() => _rootFolder = null;

  void rebuild() => assetsNeedRebuild.sink.add(null);

  Future<List<AssetFile>> getFiles({
    bool firstAddAnEmptyStream = true,
  }) async {
    // If adding empty stream is enable.
    if (firstAddAnEmptyStream) {
      // Add empty stream.
      filesStream.sink.add(null);
    }
    // Emtying files.
    _currentFiles = [];

    // Get workspace id.
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null) {
      // Dialogs().showMainDialog(content: Text('No selected workspace.'));
      return [];
    }

    // Get folders list.
    UsersResponse<List> response =
        await _boldCastAPI.assets.getFiles(workspaceId: workspaceId);

    // folders list.
    List<AssetFile> files = [];

    // If received data is not null.
    if (response.response != null) {
      response.response!.forEach((file) {
        // Parse file data to model.
        AssetFile _file = AssetFile.fromMap(file);
        // Add to files.
        files.add(_file);

        if (_file.parentFolder?.id == _rootFolder?.id) {
          _currentFiles.add(_file);
        }
      });

      // Received folders add to stream
      filesStream.sink.add(files);
    }

    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return files;
  }

  Future deleteAsset({required AssetFile file}) async {
    UsersResponse<bool> assetWasDeleted =
        await _boldCastAPI.assets.deleteAsset(fileId: file.id.toString());

    if (assetWasDeleted.response!) {
      _currentFiles.remove(file);
    } else if (assetWasDeleted.error?.message?.isNotEmpty ?? false) {
      Dialogs()
          .showMainDialog(content: Text(assetWasDeleted.error?.message ?? ''));
    }
    return;
  }

  Future deleteAssets({
    required List<AssetFile> files,
    required List<AssetFolder> folders,
  }) async {
    List<int?> _identifiers =
        List.generate(files.length, (index) => files[index].id);

    if (folders.length > 0) {
      folders.forEach((folder) {
        deleteFolder(folder: folder);
      });
    }

    UsersResponse<bool> assetWasDeleted =
        await _boldCastAPI.assets.deleteAssets(files: _identifiers);

    if (assetWasDeleted.response!) {
      _currentFiles
          .removeWhere((element) => _identifiers.contains(element?.id));

      await getFolders(firstAddAnEmptyStream: false);
      await getFiles(firstAddAnEmptyStream: false);
      AppModel().assets.rebuild();
    } else if (assetWasDeleted.error?.message?.isNotEmpty ?? false) {
      Dialogs()
          .showMainDialog(content: Text(assetWasDeleted.error?.message ?? ''));
    }

    return;
  }

  Future moveFiles({
    required List<AssetFile> files,
    required List<AssetFolder>? folders,
    int? parentFolderId,
  }) async {
    UsersResponse<bool> assetWasUpdated = UsersResponse(response: false);

    if (files.length > 0) {
      List<int?> _identifiers =
          List.generate(files.length, (index) => files[index].id);

      assetWasUpdated = await _boldCastAPI.assets.updateFiles(
        files: _identifiers,
        parentFolderId: parentFolderId,
      );
    }

    if (folders != null && folders.length > 0) {
      List<int?> _folderIdentifiers =
          List.generate(folders.length, (index) => folders[index].id);

      assetWasUpdated = await _boldCastAPI.assets.updateFolders(
        files: _folderIdentifiers,
        parentFolderId: parentFolderId,
      );
    }

    if (assetWasUpdated.response ?? false) {
      await getFolders();
      await getFiles();
      assetsNeedRebuild.sink.add(null);
    } else if (assetWasUpdated.error?.message?.isNotEmpty ?? false) {
      Future.delayed(Duration(seconds: 1), () {
        Dialogs().showMessage(
          title: assetWasUpdated.error?.message ?? '',
          showWarningTitle: true,
        );
      });
    }
    return;
  }

  Future updateFolder({
    required AssetFolder folder,
    String? folderName,
    int? parentFolderId,
  }) async {
    UsersResponse<bool> assetWasUpdated =
        await _boldCastAPI.assets.updateFolder(
      folderId: folder.id.toString(),
      parentFolderId: parentFolderId,
      name: folderName,
    );

    if (assetWasUpdated.response ?? false) {
      await getFolders();
      await getFiles();
      assetsNeedRebuild.sink.add(null);
    } else if (assetWasUpdated.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(
        title: assetWasUpdated.error?.message ?? '',
        showWarningTitle: true,
      );
    }
    return;
  }

  Future updateFile({
    required AssetFile file,
    String? fileName,
    int? parentFolderId,
  }) async {
    UsersResponse<bool> assetWasUpdated = await _boldCastAPI.assets.updateFile(
        fileId: file.id.toString(),
        name: fileName,
        parentFolderId: parentFolderId);

    if (assetWasUpdated.response ?? false) {
      await getFolders();
      await getFiles();
    } else if (assetWasUpdated.error?.message?.isNotEmpty ?? false) {
      Dialogs()
          .showMainDialog(content: Text(assetWasUpdated.error?.message ?? ''));
    }
    return;
  }

  Future deleteFolder({required AssetFolder folder}) async {
    UsersResponse<bool> fileWasDeleted =
        await _boldCastAPI.assets.deleteFolder(folderId: folder.id.toString());

    if (fileWasDeleted.response!) {
      _currentFolders.remove(folder);
    } else if (fileWasDeleted.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: fileWasDeleted.error!.message);
    }
    return;
  }

  Future<void> addAsset({required Map? fileInfo}) async {
    UsersResponse<bool> uploadResounse =
        await _boldCastAPI.assets.addAsset(fileInfo: fileInfo);

    if (uploadResounse.response!) {
      List<Future> futures = [
        AppModel().assets.getFiles(firstAddAnEmptyStream: false),
        AppModel().assets.getFolders(firstAddAnEmptyStream: false),
      ];
      await Future.wait(futures);
    } else if (uploadResounse.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: uploadResounse.error!.message);
    }
  }

  Future<void> addFolder({
    required String folderName,
  }) async {
    AssetFolder folder;
    UsersResponse<Map> uploadResponse = await _boldCastAPI.assets
        .addFolder(folderName: folderName, parentId: rootFolder?.id);

    if (uploadResponse.response != null) {
      folder =
          AssetFolder.fromMap(uploadResponse.response as Map<String, dynamic>);
    } else if (uploadResponse.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: uploadResponse.error!.message);
    }

    await AppModel().assets.getFolders();
  }

  Future<Map?> getUploadedFileMetadata({
    required String handle,
    required String? policy,
    required String? signature,
    required int? workspaceId,
  }) async {
    Map? fileInfo;
    // Get uploaded file metadata.
    UsersResponse<Map> response =
        await _boldCastAPI.assets.getUploadedFileMetadataFromFilestack(
      handle: handle,
      policy: policy,
      signature: signature,
    );

    // If data is exists.
    if (response.response != null && workspaceId != null) {
      fileInfo = {
        'workspaceId': workspaceId,
        'assets': [
          {
            'assetExtension': response.response!['mimetype'],
            'assetName': response.response!['filename'],
            'assetKey': response.response!['key'],
            'assetPath': response.response!['path'],
            'parentId': rootFolder!.id
          }
        ]
      };
    }

    // If response have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return fileInfo;
  }

  Future<Map?> getSecurity() async {
    // Get workspace id.
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    Map? data = {};
    if (workspaceId == null) return data;

    UsersResponse<Map> security =
        await _boldCastAPI.assets.getSecurity(workspaceId: workspaceId);

    if (security.response != null) {
      data = security.response;
    } else if (security.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: security.error!.message);
    }

    return data;
  }

  Future<void> downloadAsset({required AssetFile file}) async {
    Map<Permission, PermissionStatus> status =
        await [Permission.storage].request();
    PermissionStatus? storageAccessStatus = status[Permission.storage];

    bool _hasAndroidAccess =
        (storageAccessStatus?.isGranted ?? false) && Platform.isAndroid;

    if (_hasAndroidAccess || Platform.isIOS) {
      String url =
          '${BoldcastUrls().assetsFilesUrl}${file.id}${BoldcastUrls().download}';
      if (file.assetName != null) {
        await _boldCastAPI.assets
            .downloadFile(url: url, fileName: file.assetName!);
      }
    } else if (!_hasAndroidAccess) {
      Dialogs().showMessage(
        showWarningTitle: true,
        title:
            AppLocalizations.of(GlobalContext.context)!.storageAccessHasDenied,
      );
    }
  }
}
