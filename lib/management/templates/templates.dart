import 'package:flutter/material.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/playlist_template.dart';

/// Contains actions specific for `Templates`.
/// `Templates` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Templates {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  Future<List<PlaylistTemplate?>> getTemplates() async {
    List<PlaylistTemplate?> templates = [];

    // Get templates
    UsersResponse<List> response = await _boldCastAPI.templates.getTemplates();
    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_template) {
        // Object convert to favorite model.
        PlaylistTemplate template = PlaylistTemplate.fromMap(_template);

        // Each playlist add to playlists.
        templates.add(template);
      });
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return templates;
  }


}
