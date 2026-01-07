import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection_item.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectionOptions extends StatefulWidget {
  final OAuthConnectionItem? connection;
  final Function(bool) isLoading;
  ConnectionOptions({required this.connection, required this.isLoading});

  @override
  _ConnectionOptionsState createState() => _ConnectionOptionsState();
}

class _ConnectionOptionsState extends State<ConnectionOptions> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Style object.
  final IntegrationTileStyles _styles = IntegrationTileStyles();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _header(),
        _revoke(),
      ],
    );
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.integration,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.integrations,
            size: _styles.mainIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget _revoke() {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
          leading: Icon(
            CustomIcons.edit,
            size: _styles.tileIconWidth,
            color: Theme.of(context)
                .secondaryHeaderColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
          ),
          title: Text(
            locals.revoke,
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          onTap: () async {
            if (await canLaunch(widget.connection?.revokeUrl ?? '')) {
              UsersResponse<String?> data = await AppModel().auth.getToken();
              String url = widget.connection!.revokeUrl!;
              if (data.error?.message == null &&
                  (data.response?.trim().isNotEmpty ?? false)) {
                url += '?token=${data.response}';
              }
              Navigator.of(context).pop();
              await launch(
                url,
                headers: {'Authorization': ApiHeaders.authorization},
                forceWebView: false,
                forceSafariVC: false,
              );
            }
          }),
    );
  }
}
