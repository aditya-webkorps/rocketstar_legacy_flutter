import 'package:flutter/widgets.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/user_request.dart';

/// Contains actions specific for `UserResponse`.
/// `UserResponse` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class UserResponse {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  Future<List<UserRequest?>> getUserResponses() async {
    // Get invitations list.
    UsersResponse<List> response =
        await _boldCastAPI.userRequests.getUserRequests();

    List<UserRequest?> userRequests = [];

    // Id receivet data is not null/
    if (response.response != null) {
      response.response?.forEach((_data) {
        UserRequest userRequest = UserRequest.fromMap(_data);
        userRequests.add(userRequest);
      });
    }

    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return userRequests;
  }

  Future<List<UserRequest?>> addUserResponses({
    required int? requestType,
    required String comment,
  }) async {
    // Get invitations list.
    UsersResponse<List> response = await _boldCastAPI.userRequests
        .addUserRequest(comment: comment, requestType: requestType);

    List<UserRequest?> userRequests = [];

    // If receivet data is not null/
    // if (response.response != null) {
    //   response?.response?.forEach((_data) {
    //     UserRequest userRequest = UserRequest.fromMap(_data);
    //     userRequests.add(userRequest);
    //   });
    // }

    // If request have an error.
    if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return userRequests;
  }
}
