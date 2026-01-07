import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/integration_type.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/management/app_model.dart';

class OAuthIntegrations {
  Future<void> openOAuthIntegration({
    required IntegrationType type,
  }) async {
    UsersResponse<String> data = await AppModel().auth.getToken();
    num? _workspaceId = AppModel().workspaces.selectedWorkspace?.id;

    String url =
        '${BoldcastUrls().baseUrl}/${type.type}/$_workspaceId${BoldcastUrls().oauthMobileLogin}';

    if (data.error?.message == null &&
        (data.response?.trim().isNotEmpty ?? false)) {
      url += '?token=${data.response}';
    }

    if (await canLaunch(url)) {
      await launch(
        url,
        headers: {'Authorization': ApiHeaders.authorization},
        forceWebView: false,
        forceSafariVC: false,
      );
    }

    AppModel().user.getUserInformation();
  }
}
