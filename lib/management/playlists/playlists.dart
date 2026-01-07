import 'package:flutter/material.dart';

import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/selected_droprdown.dart';
import 'package:boldcast_v3/model/user_favorite.dart';
import 'package:boldcast_v3/model/workspace.dart';

/// Contains actions specific for `Playlists`.
/// `Playlists` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Playlists {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();
  final BehaviorSubject<List<Playlist?>?> playlistsStream =
      BehaviorSubject<List<Playlist?>?>();
  final BehaviorSubject<List<int?>?> favoritePlaylistIds =
      BehaviorSubject<List<int?>?>();
  final BehaviorSubject<List<Playlist?>?> favoritePlaylist =
      BehaviorSubject<List<Playlist?>?>();

  Playlist? findPlaylistWithId({required int? id}) {
    return (playlistsStream.value ?? []).firstWhere(
      (Playlist? item) => item!.id == id,
      orElse: () => null,
    );
  }

  Future<List<Playlist?>> getFavorites() async {
    List<Playlist?> favorites = [];
    List<int?> favoriteIds = [];

    // Get playlists bu workspace id.
    UsersResponse<List> response =
        await _api.favorites.getFavorites(resourceType: 'playlist');

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_favorite) {
        // Object convert to favorite model.
        _favorite['resource'] = Playlist.fromMap(_favorite['resource']);
        UserFavorite<Playlist> favorite =
            UserFavorite<Playlist>.fromMap(_favorite);
        favoriteIds.add(favorite.resource!.id);

        // Each playlist add to playlists.
        favorites.add(favorite.resource);
      });

      favoritePlaylistIds.sink.add(favoriteIds);
      favoritePlaylist.sink.add(favorites);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return favorites;
  }

  Future<void> addPlaylistToFavorites({
    required int? resourceId,
  }) async {
    favoritePlaylistIds.sink.add(
      (favoritePlaylistIds.value ?? [])..add(resourceId),
    );
    //  Add favorite playlist.
    UsersResponse<bool> response =
        await _api.favorites.addPlaylist(resourceId: resourceId);

    // If response have a data.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<Playlist?> addPlaylist({
    required SelectedDropdown? template,
    required String name,
    required String description,
  }) async {
    // Get selected workspace.
    Workspace? workspace = await AppModel().workspaces.getSelectedWorkspace();

    // Playlist object.
    Playlist? playlist;

    if (workspace?.id == null) {
      return playlist;
    }

    if (template?.type == PLAYLIST) {
      UsersResponse<Map> copyResponse = await _api.playlists.copyPlaylist(
        workspaceId: workspace!.id as int?,
        playlistId: template!.id.toString(),
      );

      // If response have a data.
      if (copyResponse.response != null) {
        // Get ne playlist.
        playlist =
            Playlist.fromMap(copyResponse.response as Map<String, dynamic>);

        UsersResponse<Map> response = await _api.playlists.updatePlaylist(
          playlistName: name,
          description: description,
          playlistId: playlist.id.toString(),
        );
        // If response have a data.
        if (response.response != null) {
          // Get ne playlist.
          playlist =
              Playlist.fromMap(response.response as Map<String, dynamic>);

          playlistsStream.sink.add(playlistsStream.value ?? []
            ..insert(0, playlist));
        }
      }
      // If operation failed.
      else if (copyResponse.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: copyResponse.error!.message);
      }
    } else {
      //  Add favorite playlist.
      UsersResponse<Map> response = await _api.playlists.addPlaylists(
        workspaceId: workspace!.id as int?,
        templateId: template?.id,
        name: name,
        description: description,
      );

      // If response have a data.
      if (response.response != null) {
        // Get ne playlist.
        playlist = Playlist.fromMap(response.response as Map<String, dynamic>);

        List<Playlist?> _playlists = playlistsStream.stream.value ?? []
          ..add(playlist);
        _playlists
            .sort((a, b) => a!.positionNumber!.compareTo(b!.positionNumber!));

        // New playlist add to stream.
        playlistsStream.sink.add(_playlists);
      }
      // If operation failed.
      else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return playlist;
  }

  Future<void> reorderPlaylists({
    List<Map<String, int?>>? reorderedData,
  }) async {
    UsersResponse<bool> operationIsSucceeded =
        await _api.playlists.reorderPlaylists(reorderedData: reorderedData);

    if (!operationIsSucceeded.response!) {
      Dialogs()
          .showMainDialog(content: Text(operationIsSucceeded.error!.message!));
    }
  }

  Future<Playlist?> copyPlaylist({
    required String playlistId,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Get selected workspace.
    int? workspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    // Playlist object.
    Playlist? playlist;

    if (workspaceId == null) return playlist;

    //  Copy playlist.
    UsersResponse<Map> response = await _api.playlists.copyPlaylist(
      workspaceId: workspaceId,
      playlistId: playlistId,
    );

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      playlist = Playlist.fromMap(response.response as Map<String, dynamic>);

      // Update stream.
      playlistsStream.sink.add(playlistsStream.value ?? []
        ..add(playlist));
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return playlist;
  }

  Future<void> lockPlaylist({
    required int? playlistId,
    required bool? isLocked,
  }) async {
    List<Playlist?> playlists = AppModel().playlist.playlistsStream.value ?? [];
    List<Playlist?> _playlists = [];
    for (Playlist? _playlist in playlists) {
      if (_playlist!.id == playlistId) {
        _playlists.add(_playlist?.copyWith(isLocked: isLocked));
        continue;
      }
      _playlists.add(_playlist);
    }
    // playlistsStream.sink.add(_playlists);
    UsersResponse<Map> response = await _api.playlists.lockPlaylist(
      playlistId: playlistId,
    );

    if (response.response != null) {
      _playlists = [];
      for (Playlist? _playlist in playlists) {
        if (_playlist!.id == playlistId) {
          _playlists
              .add(Playlist.fromMap(response.response as Map<String, dynamic>));
          continue;
        }
        _playlists.add(_playlist);
      }
      playlistsStream.sink.add(_playlists);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<Playlist?> updatePlaylist({
    required String playlistName,
    required String description,
    required String playlistId,
    bool? isLocked,
  }) async {
    // Playlist object.
    Playlist? playlist;

    //  Add favorite playlist.
    UsersResponse<Map> response = await _api.playlists.updatePlaylist(
      playlistName: playlistName,
      playlistId: playlistId,
      description: description,
      isLocked: isLocked,
    );

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      playlist = Playlist.fromMap(response.response as Map<String, dynamic>);

      for (int index = 0;
          index < (playlistsStream.stream.value ?? []).length;
          index++) {
        if (playlistsStream.stream.value?[index]!.id.toString() == playlistId) {
          List<Playlist?> playlists = playlistsStream.stream.value ?? [];
          playlists[index] = playlist;
          playlistsStream.sink.add(playlists);
          break;
        }
      }
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return playlist;
  }

  Future<void> deletePlaylistFromFavorites({
    required int? playlistId,
  }) async {
    favoritePlaylistIds.sink.add(
      favoritePlaylistIds.value ?? []
        ..remove(playlistId),
    );
    // Delete favorite playlist.
    UsersResponse<bool> response =
        await _api.favorites.deletePlaylist(playlistId: playlistId);

    // If response have a data.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> addTags({
    required int? playlistId,
    required List? tags,
  }) async {
    // Add playlist tags.
    await _api.playlists.addTags(playlistId: playlistId, tags: tags);
  }

  Future<void> deletePlaylist({
    required Playlist playlist,
  }) async {
    // Delete favorite playlist.
    UsersResponse<bool> response =
        await _api.playlists.deletePlaylist(playlistId: playlist.id);

    // If playlist was deleted.
    if (response.response!) {
      playlistsStream.sink.add(playlistsStream.stream.value ?? []
        ..remove(playlist));
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<Playlist?> getPlaylist({
    required int? playlistId,
  }) async {
    Playlist? playlist;
    // Delete favorite playlist.
    UsersResponse<Map> response =
        await _api.playlists.getPlaylist(playlistId: playlistId);

    // If playlist was deleted.
    if (response.response != null) {
      playlist = Playlist.fromMap(response.response as Map<String, dynamic>);

      List<Playlist?> playlistsArray = playlistsStream.stream.value ?? []
        ..where((Playlist? _playlist) {
          if (_playlist!.id == playlist!.id) {
            return false;
          }
          return true;
        }).toList();

      playlistsStream.sink.add(playlistsArray..add(playlist));
      return playlist;
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return playlist;
  }

  Future<List<Playlist?>> getPlaylistsByWorkspaceId({
    String? workspaceId,
  }) async {
    // Playlists.
    List<Playlist?> playlists = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null) return playlists;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get playlists bu workspace id.
      UsersResponse<List> response = await _api.playlists
          .getPlaylistsByWorkspaceId(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((_playlist) {
          // Object convert to Playlist model.
          Playlist playlist = Playlist.fromMap(_playlist);

          // Each playlist add to playlists.
          playlists.add(playlist);
        });

        if (currentWorkspaceId.toString() == workspaceId) {
          playlists
              .sort((a, b) => a!.positionNumber!.compareTo(b!.positionNumber!));
          playlistsStream.sink.add([]);
          playlistsStream.sink.add(playlists);
        }
      }
    } else {
      // Show dialog.
      Dialogs().showMainDialog(
        content: Text(
            AppLocalizations.of(GlobalContext.context)!.pleaserSelectWorkspace),
      );
    }
    return playlists;
  }

  String playlistDuration({required Playlist? playlist}) {
    double duration = 0;
    String durationInSeconds = "00:00";
    if (playlist?.slides != null && playlist!.slides!.isNotEmpty) {
      playlist.slides!.forEach((slide) {
        bool _slideIsEnable = AppModel().slide.slideIsEnables(slide: slide);

        if (_slideIsEnable) {
          duration += slide.durationInSeconds!;
        }
      });

      String hour = (duration / 60).floor().toString();
      if (hour.length == 1) {
        hour = '0$hour';
      }
      String minute = (duration % 60).floor().toString();
      if (minute.length == 1) {
        minute = '0$minute';
      }
      durationInSeconds = '$hour:$minute';
    }
    return durationInSeconds;
  }
}
