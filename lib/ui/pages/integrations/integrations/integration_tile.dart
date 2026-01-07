import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection_item.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/connection_options.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_options.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_dialog.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationTile extends StatefulWidget {
  final WorkspaceIntegration? integration;
  final OAuthConnectionItem? connection;
  final Function(bool) isLoading;

  IntegrationTile({
    this.integration,
    this.connection,
    required this.isLoading,
  });

  @override
  _IntegrationTileState createState() =>
      _IntegrationTileState(integration: integration, connection: connection);
}

class _IntegrationTileState extends State<IntegrationTile> {
  // Selected RecipientBrief.
  WorkspaceIntegration? integration;
  OAuthConnectionItem? connection;

  _IntegrationTileState({
    required this.integration,
    required this.connection,
  });

  final IntegrationTileStyles _styles = IntegrationTileStyles();

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        orientation = MediaQuery.of(context).orientation;

        double height = DynamicSize.size(
          screenWidth: MediaQuery.of(context).size.width,
          size: _styles.tileHeight,
        );

        if (orientation == Orientation.landscape)
          height = _styles.landscapeTileHeight;

        return InkWell(
          onTap: widget.integration?.integrationType != null
              ? () {
                  AppModel()
                      .integrations
                      .setIntegration(integration: widget.integration);
                  Dialogs().showMainDialog(
                    expandedByHeight: false,
                    content: IntegrationForm(
                      child: IntegrationDialog(
                        workspaceIntegration: widget.integration!,
                        editable: true,
                        integration: widget.integration!.integrationType!,
                      ),
                    ),
                  );
                }
              : null,
          child: Container(
            height: height,
            padding: _styles.leftPadding,
            margin: EdgeInsets.all(
              DynamicSize.size(
                screenWidth: MediaQuery.of(context).size.width,
                size: _styles.marginAll,
              ),
            ),
            decoration: BoxDecoration(
              borderRadius: _styles.circularBorderRadius,
              border: Border.all(
                width: _styles.borderWidth,
                color: Theme.of(context)
                    .disabledColor
                    .withOpacity(AppThemes.OPACITY_HIGH),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: _styles.iconPadding,
                  child: integration?.integrationType?.image ??
                      connection?.integrationType?.image ??
                      Container(),
                ),
                metadata(),
                options(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget metadata() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          header(),
          subheader(),
        ],
      ),
    );
  }

  Widget subheader() {
    String? text = "";
    if (connection?.type?.isNotEmpty ?? false) {
      text =
          '${connection?.type![0].toUpperCase()}${connection?.type?.substring(1)}';
    }
    if (integration?.type == "grafana") {
      text = "Grafana API Key";
    } else if (integration?.type == "securedwebsite") {
      text = "Secured Website";
    } else if (integration?.type == "tableau") {
      text = "Tableau Personal Access Tokens";
    } else if (integration?.type == "googlemaps") {
      text = "Google Maps API Key";
    } else if (integration?.type == "ssrs") {
      text = "SSRS";
    } else if (integration?.type == "aws") {
      text = "AWS";
    }

    return Text(
      text,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_REGULAR,
            color: Theme.of(context)
                .secondaryHeaderColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
          ),
    );
  }

  Widget header() {
    return Text(
      connection?.name ?? integration?.name ?? '',
      overflow: TextOverflow.ellipsis,
      maxLines: _styles.metadataMaxLine,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
            color: Theme.of(context).secondaryHeaderColor,
          ),
    );
  }

  Widget options() {
    return IconButton(
      icon: Icon(Icons.more_vert),
      color: Theme.of(context).secondaryHeaderColor,
      onPressed: () {
        Dialogs().showMainDialog(
          expandedByHeight: false,
          content: connection != null
              ? ConnectionOptions(
                  connection: connection,
                  isLoading: widget.isLoading,
                )
              : IntegrationOptions(
                  integration: integration,
                  isLoading: widget.isLoading,
                ),
        );
      },
    );
  }
}
