import 'package:flutter/material.dart';

import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/management/ui_functions/ui_functions.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';

class EditIntegration extends StatefulWidget {
  final Function(bool) isLoading;

  EditIntegration({
    required this.isLoading,
  });

  @override
  _EditIntegrationState createState() => _EditIntegrationState();
}

class _EditIntegrationState extends State<EditIntegration> {
  // Controllers.
  final TextEditingController clientIdController = TextEditingController();
  final TextEditingController clientSecretController = TextEditingController();
  final TextEditingController expiresAtController = TextEditingController();
  String? selectedDateString;
  DateTime? selectedDate;

  WorkspaceIntegration? workspaceIntegration;

  String fieldValue = '';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Style object.
  final IntegrationTileStyles _styles = IntegrationTileStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _header(),
            icon(),
            name(),
            info(),
            clientId(),
            clientSecret(),
            _pickerTile(),
            _update(),
          ],
        ),
      ),
    );
  }

  Widget name() {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
              padding: _styles.namePadding,
              child: Text(workspaceIntegration!.name!))
        ],
      ),
    );
  }

  Widget info() {
    return Container(
      child: Row(
        children: <Widget>[
          Text(locals.updateIntegrationsMessage,
              style: Theme.of(context).primaryTextTheme.titleSmall)
        ],
      ),
    );
  }

  Widget icon() {
    if (workspaceIntegration!.type == "grafana") {
      return Image.asset(AppImages.grafana, width: _styles.windowIconWidth);
    } else if (workspaceIntegration!.type == "securedwebsite") {
      return Image.asset(AppImages.securedWebsite,
          width: _styles.windowIconWidth);
    } else if (workspaceIntegration?.type == "tableau") {
      return Image.asset(AppImages.tableau, width: _styles.windowIconWidth);
    } else if (workspaceIntegration?.type == "googlemaps") {
      return Image.asset(AppImages.googleMaps, width: _styles.windowIconWidth);
    }

    return Container();
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.updateIntegration,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.integrations,
            size: _styles.tileIconWidth,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget clientId() {
    String label = '';
    bool visible = true;
    bool enabled = true;
    if (workspaceIntegration!.type == "grafana") {
      label = locals.grafanaClientIdLabel;
      enabled = false;
      clientIdController.text = 'api_key';
    } else if (workspaceIntegration!.type == "tableau") {
      label = locals.tableauClientIdLabel;
    } else if (workspaceIntegration!.type == "googlemaps") {
      label = locals.googleMapsClientIdLabel;
      visible = false;
      clientIdController.text = 'Google Maps API';
    } else if (workspaceIntegration!.type == "securedwebsite") {
      label = locals.securedWebsiteClientIdLabel;
    }

    return Visibility(
        visible: visible,
        child: TextFormField(
          enabled: enabled,
          controller: clientIdController,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context).secondaryHeaderColor,
                ),
          ),
          validator: (_) => clientIdController.text.trim().isNotEmpty
              ? null
              : locals.cannotBeEmpty,
        ));
  }

  Widget clientSecret() {
    String label = '';
    if (workspaceIntegration!.type == "grafana") {
      label = locals.grafanaClientSecretLabel;
    } else if (workspaceIntegration!.type == "tableau") {
      label = locals.tableauClientSecretLabel;
    } else if (workspaceIntegration!.type == "googlemaps") {
      label = locals.googleMapsClientSecretLabel;
    } else if (workspaceIntegration!.type == "securedwebsite") {
      label = locals.securedWebsiteClientSecretLabel;
    }

    return TextFormField(
      controller: clientSecretController,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) => clientSecretController.text.trim().isNotEmpty
          ? null
          : locals.cannotBeEmpty,
    );
  }

  Widget expiresAt() {
    return TextFormField(
      controller: expiresAtController,
      decoration: InputDecoration(
        labelText: locals.workspaceIntegrationExpirationLabel,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) => expiresAtController.text.trim().isNotEmpty
          ? null
          : locals.cannotBeEmpty,
    );
  }

  Widget _update() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.update.toUpperCase(),
      onTap: () async {
        bool formIsValid = _formKey.currentState!.validate();
        if (formIsValid) {
          widget.isLoading(true);
          Navigator.of(context).pop();
          await AppModel().integrations.updateWorkspaceIntegration(
              integrationId: workspaceIntegration?.id,
              clientId: clientIdController.text,
              clientSecret: clientSecretController.text,
              expiresAt: selectedDate?.millisecondsSinceEpoch ?? 0);

          widget.isLoading(false);
        }
      },
    );
  }

  Widget _pickerTile() {
    String? dateText = selectedDateString;

    return Padding(
      padding: _styles.pickerTileVerticalPadding,
      child: Column(
        children: <Widget>[
          _pickerHeader(),
          Row(
            children: <Widget>[
              _textFormField(text: dateText),
              _datePickerButton(),
              _hoursDropdown(),
              _minutesDropdown(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pickerHeader() {
    return Row(
      children: <Widget>[
        Expanded(flex: 3, child: Text(locals.date)),
        Container(
            width:
                _styles.datePickerIconSize * _styles.pickerHeaderSpaceFactor),
        Expanded(flex: 2, child: Text(locals.hour)),
        Expanded(flex: 2, child: Text(locals.minutes)),
      ],
    );
  }

  Widget _textFormField({required String? text}) {
    return Expanded(
      flex: 3,
      child: TextFormField(
        controller: TextEditingController(
          text: text,
        ),
        decoration: InputDecoration(
            hintText: locals.date,
            hintStyle: Theme.of(context)
                .primaryTextTheme
                .displaySmall
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
            border: UnderlineInputBorder(
                borderSide: BorderSide(
                    width: _styles.pickerTileUnderlineHeight,
                    color: Theme.of(context).colorScheme.secondary))),
        autovalidateMode: AutovalidateMode.always,
        readOnly: true,
      ),
    );
  }

  Widget _datePickerButton() {
    return Expanded(
      flex: 1,
      child: Theme(
        data: ThemeData(
          primaryColor: Theme.of(context).scaffoldBackgroundColor,
          colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
        ),
        child: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: Icon(Icons.event, size: _styles.datePickerIconSize),
              onPressed: () async {
                DateTime now = DateTime.now();
                selectedDate = await showDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: DateTime(1970),
                  lastDate: DateTime(2200),
                );

                if (selectedDate != null)
                  selectedDateString = DateHelper.mmddyyy.format(selectedDate!);

                if (mounted) setState(() {});
              },
            );
          },
        ),
      ),
    );
  }

  Widget _hoursDropdown() {
    int hours = 0;
    if (selectedDate != null) {
      hours = selectedDate!.hour;
    }
    return Expanded(
      flex: 2,
      child: Container(
        height: _styles.pickerTileHeight,
        margin: _styles.hoursDropdownMarginRight,
        child: DropdownButton<int>(
          underline: Container(
            height: _styles.pickerTileUnderlineHeight,
            color: Theme.of(context).colorScheme.secondary,
          ),
          disabledHint: Text('$hours'.length == 1 ? '0$hours' : locals.hour,
              style: Theme.of(context)
                  .primaryTextTheme
                  .displaySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
          onChanged: (int? value) {
            if (mounted) {
              setState(() {
                selectedDate = DateTime(
                  selectedDate!.year,
                  selectedDate!.month,
                  selectedDate!.day,
                  value!,
                  selectedDate!.minute,
                );
              });
            }
          },
          items: UiFunctions().generateHoursDropdown(),
          iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
          value: hours,
        ),
      ),
    );
  }

  Widget _minutesDropdown() {
    int minutes = 0;
    if (selectedDate != null) minutes = selectedDate!.minute;

    return Expanded(
      flex: 2,
      child: Container(
        height: _styles.pickerTileHeight,
        child: DropdownButton<int>(
          underline: Container(
            height: _styles.pickerTileUnderlineHeight,
            color: Theme.of(context).colorScheme.secondary,
          ),
          onChanged: (int? value) {
            if (mounted) {
              setState(() {
                selectedDate = DateTime(
                  selectedDate!.year,
                  selectedDate!.month,
                  selectedDate!.day,
                  selectedDate!.hour,
                  value!,
                );
              });
            }
          },
          disabledHint: Text(
              '$minutes'.length == 1 ? '0$minutes' : locals.minutes,
              style: Theme.of(context)
                  .primaryTextTheme
                  .displaySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
          iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
          items: UiFunctions().generateMinutesDropdown(),
          value: minutes,
        ),
      ),
    );
  }

  void init() =>
      workspaceIntegration = AppModel().integrations.getIntegration();

  @override
  void dispose() {
    // Remove selected recipient.
    AppModel().recipients.setRecipient(recipient: null);
    super.dispose();
  }
}
