import 'dart:async';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:rxdart/rxdart.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart' show UsersResponse;
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/model/user_invitations.dart';

/// Contains actions specific for `Users`.
/// `Users` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Users {
  final BehaviorSubject<UserPersonal?> userPersonalStream =
      BehaviorSubject<UserPersonal?>();
  final BehaviorSubject<List<UserInvitation?>> userInvitationsStream =
      BehaviorSubject<List<UserInvitation?>>();

  // The instance of BoldCastAPI.
  final BoldCastAPI _baseProjectAPI = BoldCastAPI();

  Future getUserInformation({bool firstAddAnEmptyStream = true}) async {
    // User information object.
    UserPersonal userPersonal;

    getInvitations();

    // If adding empty stream is enable.
    if (firstAddAnEmptyStream) {
      // Add empty stream.
      userPersonalStream.sink.add(null);
    }
    // Get user Information.
    UsersResponse<Map<dynamic, dynamic>> response =
        await _baseProjectAPI.users.getUserInformation();

    // If data is not null.
    if (response.response != null) {
      // Map convert to UserPersonal object.
      userPersonal = UserPersonal.fromMap(response.response!);

      // User info add to stram.
      userPersonalStream.sink.add(userPersonal);
    }
    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future updateUserInfo({required UserPersonal user}) async {
    // Update user Information.
    UsersResponse<Map> response =
        await _baseProjectAPI.users.updateUserInfo(user: user);

    if (response.response != null && response.response!.isNotEmpty) {
      // Fetch user info.
      await getUserInformation(firstAddAnEmptyStream: false);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  // Retrieve invitations
  Future getInvitations() async {
    UsersResponse<List> response = await _baseProjectAPI.users.getInvitations();

    List<UserInvitation> invitations = [];
    response.response?.forEach((_invitation) {
      // Object convert to Playlist model.
      UserInvitation invitation = UserInvitation.fromMap(_invitation);

      // Each playlist add to playlists.
      invitations.add(invitation);
    });

    userInvitationsStream.sink.add(invitations);

    return invitations;
  }

  Future changePassword() async {
    // Change password request.
    UsersResponse<Map> data = await _baseProjectAPI.users.changePassword();

    if (data.response != null) {
      // Loacalization object.
      final AppLocalizations locals =
          AppLocalizations.of(GlobalContext.context)!;

      // If request has been successfully.
      if (data.response!['success']) {
        // Show  success dialog.
        Dialogs().showMessage(
          showWarningTitle: false,
          title: locals.aPasswordChangeRequestHasBeenSent,
        );
      } else {
        // Show  success dialog.
        Dialogs()
            .showMessage(title: locals.aPasswordChangeRequestHasBeenFailed);
      }
    }
  }
}
