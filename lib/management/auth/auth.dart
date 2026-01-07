import 'dart:async';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:flutter/material.dart';

import 'package:rxdart/rxdart.dart';

import 'package:boldcast_v3/api/auth.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/utils/secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

/// Contains actions specific for `Auth`.
/// `Auth` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Auth {
  // Stream will provide the most recent user status.
  // At first it will be UserStatus.Checking
  final BehaviorSubject<UserStatus> userStatus = BehaviorSubject<UserStatus>();

  // The instance of BoldCastAPI.
  final BoldCastAPI api = BoldCastAPI();

  // User status, can be Checking | LogedIn | NotAuthorized
  // When the app starts UserStatus is always 'Checking'
  UserStatus _userStatus = UserStatus.Checking;

  UserStatus _userStatusState = UserStatus.Checking;

  /// Setter for userStatusState, updates the userStatus stream
  setUserStatusState(UserStatus state) {
    _userStatusState = state;
    userStatus.sink.add(_userStatusState);
  }

  /// Getter for userStatusState
  UserStatus get userStatusState => _userStatusState;

  Auth() {
    // Set initial value for userStatus stream.
    setUserStatusState(_userStatus);
  }

  Future<UsersResponse<String>> getToken() => api.auth.getToken();

  Future<bool?> enterEmail({required String email}) async {
    UsersResponse<Map?> response = await this.api.auth.enterEmail(email: email);
    bool? sso;
    if (response.response?['message']?['sso'] is bool)
      sso = response.response?['message']?['sso'];

    if (sso ?? false) {
      if (await canLaunch(response.response?['message']?['url'])) {
        await launch(response.response?['message']?['url']);
      } else if (await canLaunch(response.response?['url'])) {
        await launch(response.response?['url']);
      }
    } else if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }

    return sso;
  }

  Future<bool> passwordReset({required String email}) async {
    UsersResponse<Map?> response =
        await this.api.auth.passwordReset(email: email);

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    } else if (response.response?['message'] is String &&
        response.response?['message'].isNotEmpty) {
      Dialogs().showMessage(title: response.response?['message']);
    }
    return response.response?['success'] ?? false;
  }

  Future<bool> login({
    required String credential1,
    required String credential2,
  }) async {
    UsersResponse<Map?> _response = await api.auth.login(
      credential1: credential1,
      credential2: credential2,
    );

    // If login processing is success.
    if (_response.response?['success'] is bool &&
        _response.response?['success'] &&
        _response.response?['message'] is String) {
      // Save ID token in Secure Storage.
      await SecureStorage()
          .write(StorageKeys.ID_TOKEN, _response.response?['message']);

      // Set Id token in local storage.
      AuthTokens.idToken = _response.response?['message'];
    }

    /// Show error message.
    else if (_response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: _response.error?.message);
    }

    return _response.response?['success'] ?? false;
  }

  Future<bool> signup({
    required String credential1,
    required String credential2,
    required String credential3,
    required bool tocAccepted,
  }) async {
    UsersResponse<Map?> _response = await api.auth.signup(
      credential1: credential1,
      credential2: credential2,
      credential3: credential3,
      tocAccepted: tocAccepted,
    );

    // If login processing is success.
    if (_response.response?['success'] is bool &&
        _response.response?['success']) {
      await login(credential1: credential1, credential2: credential2);
    }

    /// Show error message.
    else if (_response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: _response.error?.message);
    }

    return _response.response?['success'] ?? false;
  }

  Future<void> resendEmailVerification(String email) async {
    UsersResponse<String?> response =
        await this.api.auth.sendEmailVerification(email);

    AppLocalizations locals = AppLocalizations.of(
        AppKeys.navigatorKey.currentState!.overlay!.context)!;

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    } else if (response.error == null) {
      Dialogs().showMessage(
        title: locals.verifyEmailOne,
        showWarningTitle: false,
      );
    }
  }

  Future logout() async {
    // Delete all stored values in metadata.
    SecureStorage().deleteAll();

    AppModel().workspaces.workspacesStream.sink.add([]);
    AppModel().accounts.accountsStream.sink.add([]);
    AppModel().playlist.playlistsStream.sink.add([]);
    AppModel().playlist.favoritePlaylist.sink.add([]);
    AppModel().playlist.favoritePlaylistIds.sink.add([]);
    AppModel().schedules.deleteStreamData();
    AppModel().devices.devicesStream.sink.add([]);
    AppModel().user.userPersonalStream.sink.add(null);
    AppModel().devicesGroups.devicesGroupsStream.sink.add([]);
    AppModel().reports.playlistStream.sink.add([]);
    AppModel().reports.slidesStream.sink.add([]);
    AppModel().reports.systemMessagesStream.sink.add([]);
    AppModel().integrations.integrationsStream.sink.add([]);

    // Call logout endpoint in API.
    api.auth.logout();

    AuthTokens.idToken = null;
    AuthTokens.refreshToken = null;
    AuthTokens.accessToken = null;

    Navigator.of(AppKeys.navigatorKey.currentState!.overlay!.context)
        .pushNamedAndRemoveUntil(AppRoutes.auth, (_) => false);
  }
}
