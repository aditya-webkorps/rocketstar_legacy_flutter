import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/integration_type.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/integrations/integration_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/form/dynamic_fields.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'form/components/date_picker.dart';
import 'form/components/textfield.dart';

class IntegrationDialog extends StatefulWidget {
  final IntegrationType integration;
  final WorkspaceIntegration? workspaceIntegration;
  final bool editable;

  IntegrationDialog({
    required this.integration,
    this.workspaceIntegration,
    this.editable = false,
  });

  @override
  _IntegrationDialogState createState() => _IntegrationDialogState();
}

class _IntegrationDialogState extends State<IntegrationDialog> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Integration form object.
  late IntegrationForm _integration;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height *
            _integration.styles.integrationDialogMaxHeightFactor,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus,
        child: Form(
          key: IntegrationForm.of(context)?.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _header(),
              CachedNetworkImage(
                imageUrl: widget.integration.image?.imageUrl ?? '',
                width: _integration.styles.windowIconWidth,
              ),
              if (widget.editable)
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding:
                            IntegrationStyles().integrationDialogInfoPadding,
                        child: Text(
                          locals.securityReasons,
                          textAlign: TextAlign.start,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleSmall
                              ?.copyWith(
                                  color: Theme.of(context).secondaryHeaderColor,
                                  fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
                        ),
                      ),
                    ),
                  ],
                ),
              Flexible(
                child: ListView(
                  children: [
                    IntegrationNameField(),
                    IntegrationDynamicFields(
                      integration: widget.integration,
                      editable: widget.editable,
                    ),
                    IntegrationDatePicker(),
                    // widget.editable ? update() : create()
                  ],
                ),
              ),
              widget.editable ? update() : create()
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: _integration.styles.headerPaddingHorizontal,
      margin: _integration.styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.newIntegration,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.integrations,
            size: _integration.styles.tileIconWidth,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget create() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.create.toUpperCase(),
      onTap: () async {
        bool formIsValid =
            IntegrationForm.of(context)?.formKey.currentState?.validate() ??
                false;
        if (formIsValid) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          int? currentWorkspaceId =
              prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

          if (currentWorkspaceId == null ||
              (widget.integration.type?.isEmpty ?? true)) return;

          var _value = await AppModel()
              .integrations
              .clientTokenIntegrations
              .createIntegrationType(
                  data: IntegrationForm.of(context)?.getDatForApi() ?? {},
                  integrationType: widget.integration.type!);

          if (_value != null) Navigator.of(context).pop();
        }
      },
    );
  }

  Widget update() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.update.toUpperCase(),
      onTap: () async {
        bool formIsValid =
            IntegrationForm.of(context)?.formKey.currentState?.validate() ??
                false;
        if (formIsValid) {
          var _value = await AppModel()
              .integrations
              .clientTokenIntegrations
              .updateIntegrationType(
                data: IntegrationForm.of(context)?.getDatForApi() ?? {},
                integrationType: widget.integration.type!,
                integrationId: 1,
              );

          if (_value != null) Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _integration = IntegrationForm.of(context)!;
    if (_integration.nameController.text.isEmpty) {
      _integration.nameController.text =
          widget.workspaceIntegration?.name ?? '';
    }
  }

  @override
  void dispose() {
    // Remove selected recipient.
    AppModel().recipients.setRecipient(recipient: null);
    super.dispose();
  }
}
