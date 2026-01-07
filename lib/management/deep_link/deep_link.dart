import 'dart:async';

import 'package:boldcast_v3/api/auth.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/utils/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

/// Contains actions specific for `DeepLinksHandler`.
/// `DeepLinksHandler` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class DeepLinksHandler {
  final _appLinks = AppLinks();
  
  void configure() {
    _appLinks.uriLinkStream.listen((Uri uri) async {
      String? link = uri.toString();
      if (link?.contains('error=') ?? false) {
        Map<String, List<String>> _queryParameters =
            Uri.parse(link!).queryParametersAll;

        // If has error.
        if ((_queryParameters['error']?.isNotEmpty ?? false) &&
            (_queryParameters['error']?.first.isNotEmpty ?? false)) {
              
          // Close browser.
          closeWebView();

          // Show message.
          Dialogs().showMessage(title: _queryParameters['error']!.first);

          return;
        }
      } else if (link?.contains('session=') ?? false) {
        Map<String, List<String>> _queryParameters =
            Uri.parse(link!).queryParametersAll;

        // If link has a session token.
        if ((_queryParameters['session']?.isNotEmpty ?? false) &&
            _queryParameters['session']?.first is String) {
          // Store session token in local storage.
          AuthTokens.idToken = _queryParameters['session']?.first;

          // Store session token in Secure storage.
          await SecureStorage()
              .write(StorageKeys.ID_TOKEN, _queryParameters['session']!.first);

          // Close browser.
          await closeWebView();

          // Navigate to the Home page.
          Navigator.of(GlobalContext.context)
              .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);

          return;
        }
      }

      await Future.wait([
        AppModel().user.getUserInformation(),
        AppModel().accounts.getAccounts(),
        AppModel().integrations.getWorkspaceIntegrations(),
        AppModel().workspaces.getConnections(),
      ]);

      await closeWebView();

      // If user located in Account Setup page and created their first account,
      // then navigate to the Home page.
      if ((AppModel().accounts.accountsStream.value?.isNotEmpty ??
              false) &&
          AppModel().ui.routes.last == AppRoutes.accountSetup) {
        Navigator.of(GlobalContext.context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      }
    }, onError: (err) {
      debugPrint('--------- DEEPLINK  ERROR ---------');
      debugPrint(err.toString());
    });
  }
}
