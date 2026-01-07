import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_dialog.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationOptions extends StatefulWidget {
  final WorkspaceIntegration? integration;
  final Function(bool) isLoading;
  IntegrationOptions({required this.integration, required this.isLoading});

  @override
  _IntegrationOptionsState createState() => _IntegrationOptionsState();
}

class _IntegrationOptionsState extends State<IntegrationOptions> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final IntegrationTileStyles _styles = IntegrationTileStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _header(),
        _update(),
        _delete(),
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

  Widget _delete() {
    final Function() _deleteFn = () async {
      // Close options dialog.
      Navigator.of(context).pop();

      // Showconfirmation dialog and get status.
      final bool confirmed = await Dialogs().showConformationDialog(
        title: locals.deleteIntegration,
        description: locals.youAreAboutToDeleteIntegration,
      );

      // If request confirmed delete playlist
      if (confirmed) {
        // Show loading.
        widget.isLoading(true);

        // Remove recipient.
        await AppModel()
            .integrations
            .deleteWorkspaceIntegration(integration: widget.integration!);

        // Remove selected recipient.
        AppModel().recipients.setRecipient(recipient: null);

        // Hode loading.
        widget.isLoading(false);
      }
    };

    return Builder(
      builder: (context) => Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListTile(
          leading: Image.asset(AppImages.deleteLight,
              width: _styles.tileIconWidth,
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)),
          title: Text(
            locals.removeIntegrationFromWorkspace,
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context).secondaryHeaderColor,
                ),
          ),
          onTap: _deleteFn,
        ),
      ),
    );
  }

  Widget _update() {
    Function()? fn;
    if (widget.integration?.integrationType != null) {
      fn = () {
        Navigator.of(context).pop();
        Dialogs().showMainDialog(
          expandedByHeight: false,
          content: IntegrationForm(
            child: IntegrationDialog(
              editable: true,
              workspaceIntegration: widget.integration!,
              integration: widget.integration!.integrationType!,
            ),
          ),
          // content: EditIntegration(isLoading: widget.isLoading),
        );
      };
    }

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
          locals.editIntegration,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        onTap: fn,
      ),
    );
  }

  void init() =>
      AppModel().integrations.setIntegration(integration: widget.integration);
}
