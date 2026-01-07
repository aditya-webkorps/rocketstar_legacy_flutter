import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/model/user_favorite.dart';

/// Contains actions specific for `Slide`.
/// `Slide` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class SlideManagement {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();

  // Folders Stream.
  final BehaviorSubject<List<SlideTypeFull?>?> slideTypesStream =
      BehaviorSubject<List<SlideTypeFull?>?>();

  final BehaviorSubject<List<int?>?> favoriteSlidesIds =
      BehaviorSubject<List<int?>?>();

  final BehaviorSubject<List<Slide?>?> favoriteSlides =
      BehaviorSubject<List<Slide?>?>();

  bool slideIsEnables({required Slide slide}) {
    var isEnabled = true;
    if (slide.enabledTimestamp != null &&
            slide.enabledTimestamp! >= DateTime.now().millisecondsSinceEpoch ||
        slide.disabledTimestamp != null &&
            slide.disabledTimestamp! <= DateTime.now().millisecondsSinceEpoch) {
      isEnabled = false;
    }
    return isEnabled;
  }

  Future<List<Slide?>> getFavorites() async {
    List<Slide?> favorites = [];
    List<int?> favoriteIds = [];

    // Get playlists bu workspace id.
    UsersResponse<List> response =
        await _api.favorites.getFavorites(resourceType: 'slide');

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_favorite) {
        // Object convert to favorite model.
        _favorite['resource'] = Slide.fromMap(_favorite['resource']);
        UserFavorite<Slide> favorite = UserFavorite<Slide>.fromMap(_favorite);
        favoriteIds.add(favorite.resource!.id);

        // Each playlist add to playlists.
        favorites.add(favorite.resource);
      });

      favoriteSlidesIds.sink.add(favoriteIds);
      favoriteSlides.sink.add(favorites);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return favorites;
  }

  Future<void> reorderSlides({
    List<Map<String, int?>>? reorderedData,
  }) async {
    UsersResponse<bool> operationIsSucceeded =
        await _api.slides.reorderSlides(reorderedData: reorderedData);

    if (operationIsSucceeded.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: operationIsSucceeded.error!.message);
    }
  }

  Future<void> getSlideTypes() async {
    List<SlideTypeFull> types = [];
    UsersResponse<List> response = await _api.slides.getSlideTypes();

    if (response.response != null && response.response!.isNotEmpty) {
      for (Map type in response.response as List) {
        types.add(SlideTypeFull.fromMap(type as Map<String, dynamic>));
      }

      slideTypesStream.sink.add(types);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<bool> addSlide({
    required int? durationInSeconds,
    required String slideName,
    required int? playlistId,
    required int? slideTypeId,
    required Map<String, Map>? properties,
    List<String>? tags,
  }) async {
    UsersResponse<Map> response = await _api.slides.addSlide(
      durationInSeconds: durationInSeconds,
      slideName: slideName,
      playlistId: playlistId,
      properties: properties,
      slideTypeId: slideTypeId,
      tags: tags,
    );
    if (response.response != null) {
      Slide slide = Slide.fromMap(response.response as Map<String, dynamic>);
      if (slide.id != null) {
        await _api.slides
            .setSlideTags(tags: tags, slideId: slide.id.toString());

        await AppModel().playlist.getPlaylistsByWorkspaceId();
      }
    } else if (response.error?.message?.isNotEmpty ?? false) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
      return false;
    }
    return true;
  }

  String slideDuration({required Slide slide}) {
    int? duration = slide.durationInSeconds;
    String durationInSeconds = "00:00";
    if (duration != null) {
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

  Future<bool> updateSlide({
    int? durationInSeconds,
    int? playlistId,
    int? slideTypeId,
    required Slide slide,
    String? slideName,
    Map? properties,
    int? disabledTimestamp,
    int? enabledTimestamp,
    List<String>? tags,
  }) async {
    bool updated = false;
    UsersResponse<Map?>? response = await _api.slides.updateSlide(
      durationInSeconds: durationInSeconds ?? slide.durationInSeconds,
      slide: slide,
      playlistId: playlistId,
      properties: properties as Map<String, Map<dynamic, dynamic>>?,
      slideTypeId: slideTypeId ?? slide.slideType?.id,
      slideName: slideName ?? slide.slideName,
      tags: tags,
      enabledTimestamp: enabledTimestamp ?? slide.enabledTimestamp?.toInt(),
      disabledTimestamp: disabledTimestamp ?? slide.disabledTimestamp?.toInt(),
      schedules: slide.schedules!
          .map((_) =>
              {'stateId': _.state!.id, 'stateTimestamp': _.stateTimestamp})
          .toList(),
    );

    if (response?.response != null) {
      Slide slide = Slide.fromMap(response?.response as Map<String, dynamic>);
      updated = true;
      if (slide.id != null) {
        await _api.slides
            .setSlideTags(tags: tags, slideId: slide.id.toString());

        await AppModel().playlist.getPlaylistsByWorkspaceId();
        return updated;
      }
    } else if (response?.error?.message?.isNotEmpty ?? false) {
      updated = false;
      // Show message.
      Dialogs().showMessage(title: response?.error!.message);
    }
    return updated;
  }

  Future<bool?> deleteSlideError({
    required int? slideId,
    required int? errorId,
  }) async {
    bool? status;
    UsersResponse<bool> response =
        await _api.slides.deleteSlideError(slideId: slideId, errorId: errorId);

    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    status = response.response;
    return status;
  }

  Future<bool> deleteSlide({
    required Slide slide,
  }) async {
    bool slideWasDeleted = false;
    // Delete favorite playlist.
    UsersResponse<bool> response =
        await _api.slides.deleteSlide(slideId: slide.id);

    // If playlist wasn't deleted.
    if (response.error?.message != null) {
      Dialogs().showMainDialog(
        content: Text(response.error!.message!),
      );
    } else {
      slideWasDeleted = true;
      await AppModel().playlist.getPlaylistsByWorkspaceId();
    }
    return slideWasDeleted;
  }

  Future<void> deleteSlideFromFavorites({
    required int? slideId,
  }) async {
    favoriteSlidesIds.sink.add(
      (favoriteSlidesIds.value ?? [])..remove(slideId),
    );
    // Delete favorite playlist.
    UsersResponse<bool> response =
        await _api.favorites.deleteSlide(slideId: slideId);

    // If response have a data.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> addPlaylistToFavorites({
    required int? resourceId,
  }) async {
    favoriteSlidesIds.sink.add(
      (favoriteSlidesIds.value ?? [])..add(resourceId),
    );
    //  Add favorite playlist.
    UsersResponse<bool> response =
        await _api.favorites.addSlide(slideId: resourceId);

    // If response have a data.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> copySlide({
    required int? playlistId,
    required Slide slide,
  }) async {
    //  Copy playlist.
    UsersResponse<Map> response = await _api.slides.copySlide(
      playlistId: playlistId,
      slideName: slide.slideName,
      slideId: slide.id,
    );

    // If response have a data.
    if (response.response != null) {
      // Get new slide.
      Slide slide = Slide.fromMap(response.response as Map<String, dynamic>);

      List<Playlist?> playlists =
          AppModel().playlist.playlistsStream.value ?? [];

      for (Playlist? playlist in playlists) {
        if (playlist!.id == playlistId) {
          int index = playlists.indexOf(playlist);

          (playlist.slides ?? [])..add(slide);
          playlists[index] = playlist;
          AppModel().playlist.playlistsStream.sink.add(playlists);
          break;
        }
      }
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }
}
