import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/ensure_visible.dart';
import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/notification/notification_property.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/settings_styles.dart.dart';
import 'package:boldcast_v3/ui/widgets/buttons/button_with_border.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Settings extends StatefulWidget {
  final Function(Map?) onPropertiesChange;
  final Function()? nextStep;
  final Function()? previousStep;

  Settings({
    required this.onPropertiesChange,
    this.nextStep,
    this.previousStep,
  });

  @override
  _SettingsState createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  // Notification types items.
  List<DropdownMenuItem<int>> typesDropdownMenu = [];

  // Dynamic values storage objects.
  Map<String?, TextEditingController> inputControllers = {};
  Map<String?, TextEditingController> fileNameControllers = {};
  Map<String?, int?> dropdownItems = {};
  Map<String, Map> multiselectItems = {};
  Map<String, String> multiselectOptionItems = {};
  Map<String, String> oauthDropdownItems = {};
  Map<String, bool> checkboxItems = {};
  Map<String, DateTime> dateItems = {};
  Map<String, TimeOfDay> timeItems = {};
  Map<String?, FocusNode> inputNodes = {};

  // Select options validation states.
  Map<String, bool> selectOptionItemsValidationStatus = {};

  // Error text style/
  final TextStyle? errorMessageStyle = Theme.of(GlobalContext.context)
      .primaryTextTheme
      .titleMedium
      ?.copyWith(color: Theme.of(GlobalContext.context).primaryColorDark);

  // Validator object.
  final SlideFormValidators validators = SlideFormValidators();

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Dynamic fields selected values.
  Map<String, Map<String, String?>>? properties = {};

  // Selected NotificationType id.
  int? selectedNotificationTypeId;

  // Form object's key
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  final SettingsStyles _styles = SettingsStyles();

  @override
  Widget build(BuildContext context) {
    if (AppModel().notifications.selectedNotification?.notificationType?.id !=
        selectedNotificationTypeId) {
      properties = {};
      selectedNotificationTypeId =
          AppModel().notifications.selectedNotification?.notificationType?.id;

      for (var field in AppModel()
              .notifications
              .selectedNotification
              ?.notificationType
              ?.inputFields ??
          []) {
        properties!["${field['id']}"] = {};
        properties!["${field['id']}"]!["propertyValue"] = field['default'];
      }

      for (NotificationProperty field
          in AppModel().notifications.selectedNotification!.properties!) {
        properties!['${field.propertyId}'] ??= {};
        properties!["${field.propertyId}"]!["propertyValue"] =
            field.propertyValue;
      }
    }

    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          _dynamicFields(),
          _buttons(),
        ],
      ),
    );
  }

  Widget _buttons() {
    bool inputsIsValid = _formKey.currentState?.validate() ?? false;
    bool selectOptionsIsValid =
        !selectOptionItemsValidationStatus.values.contains(false);

    List<Widget> children = [
      ButtonWithBorder(
        title: locals.back,
        onTap: widget.previousStep,
      ),
      custom.FilledButton(
        title: locals.next,
        onTap: inputsIsValid && selectOptionsIsValid ? widget.nextStep : null,
      ),
    ];

    if (MediaQuery.of(context).size.width < DynamicSize.smallScreenWidth) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: children,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: children,
    );
  }

  Widget _dynamicFields() {
    return Column(
      children: (AppModel()
                  .notifications
                  .selectedNotification
                  ?.notificationType
                  ?.inputFields ??
              [])
          .map((field) {
        Widget child = Container();
        switch (field['type']) {
          case InputFieldType_Text:
            child = dynamicInputField(field: field);
            break;
          case InputFieldType_Number:
            child = dynamicInputField(field: field);
            break;
          case InputFieldType_Textarea:
            child = dynamicInputField(field: field);
            break;
          case InputFieldType_Select:
            child = dynamicSelectOption(field: field);
            break;
          case InputFieldType_Select_Channel:
            child = dynamicSelectOption(field: field);
            break;
          case InputFieldType_Select_Steps:
            child = dynamicSelectOption(field: field);
            break;
          case InputFieldType_Asset:
            child = dynamicAsset(field: field);
            break;
          case InputFieldType_Email:
            child = dynamicInputField(field: field);
            break;
          // case InputFieldType_Checkbox:
          //   child = dynamicCheckbox(field: field);
          //   break;
          // case InputFieldType_Date:
          //   child = dynamicDate(field: field);
          //   break;
          // case InputFieldType_Time:
          //   child = dynamicTime(field: field);
          //   break;
          // case InputFieldType_OAuth_Multiselect:
          //   child = dynamicMultiselect(field: field);
          //   break;
          // case InputFieldType_OAuth:
          //   child = dynamicOauthSelectOption(field: field);
          //   break;
        }
        return child;
      }).toList(),
    );
  }

  Widget dynamicInputField({required Map field}) {
    if (inputControllers[field['name']] == null) {
      // Set initial value.
      inputControllers[field['name']] = TextEditingController(
        text: properties!["${field['id']}"]!["propertyValue"],
      );

      // Change FucusNode.
      inputNodes[field['name']] = FocusNode();
    }

    Widget _suffixWidget = Container(height: .0, width: .0);

    if (field['type'] == InputFieldType_Email) {
      _suffixWidget = copyIcon(field: field);
    }
    return EnsureVisibleWhenFocused(
      focusNode: FocusNode(),
      child: TextFormField(
        autovalidateMode: AutovalidateMode.always,
        controller: inputControllers[field['name']],
        maxLines: field['type'] == InputFieldType_Textarea ? 3 : 1,
        minLines: 1,
        decoration: InputDecoration(
          errorStyle: errorMessageStyle,
          labelText: field['description'],
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          suffix: _suffixWidget,
        ),
        readOnly: field['disabled'] ?? false,
        keyboardType: field['type'] == InputFieldType_Number
            ? TextInputType.number
            : TextInputType.text,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
        validator: (_) {
          if (properties!.containsKey(field['id']) ||
              properties!.containsKey(field['id'].toString())) {
            // Store selected value in properties.
            properties!["${field['id']}"]!["propertyValue"] =
                inputControllers[field['name']]!.text;
          }

          // Validate field and get error message.
          String? message = validators.inputValidator(
            text: inputControllers[field['name']]!.text,
            field: field,
          );

          // When input is valid
          if (message != null) {
            // Emptying selected input controller.
            inputControllers[field['name']]?.clear();
          }

          // Call function and notify that properties has changed.
          widget.onPropertiesChange(properties);

          return message;
        },
      ),
    );
  }

  Widget dynamicAsset({required Map field}) {
    if (!fileNameControllers.containsKey(field['name'])) {
      fileNameControllers[field['name']] = TextEditingController();
    }

    return Padding(
      padding: _styles.paddingTop,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormField(
              autovalidateMode: AutovalidateMode.always,
              controller: fileNameControllers[field['name']],
              readOnly: true,
              decoration: InputDecoration(
                errorStyle: errorMessageStyle,
                labelText: field['description'],
                labelStyle:
                    Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
                          color: Theme.of(context).secondaryHeaderColor,
                        ),
                suffixIcon: GestureDetector(
                  child: Icon(Icons.clear),
                  onTap: () {
                    if (mounted)
                      setState(() {
                        fileNameControllers[field['name']]!.text = '';
                        properties!["${field['id']}"]!["propertyValue"] = null;
                        widget.onPropertiesChange(properties);
                      });
                  },
                ),
              ),
              validator: (_) => validators.assetValidator(
                  field: field, text: fileNameControllers[field['name']]?.text),
            ),
          ),
          _chooseFileButton(field: field),
        ],
      ),
    );
  }

  Widget dynamicSelectOption({required Map field}) {
    List<DropdownMenuItem<int>> _dropdownItems = [];

    for (var item
        in AppModel().notifications.selectedNotification!.properties!) {
      if (field['id'] == item.propertyId) {
        if (field['type'] == InputFieldType_Select_Channel) {
          for (Playlist? playlist
              in AppModel().playlist.playlistsStream.value ??
                  []) {
            if (playlist!.urlPlayerKey == item.propertyValue) {
              dropdownItems[field['name']] = playlist.id;
              break;
            }
          }
        } else {
          int? propertyId = int.tryParse(item.propertyValue ?? '');
          if (propertyId != null) {
            dropdownItems[field['name']] = propertyId;
          }
        }
        break;
      }
    }

    // Get dropdown option list.
    for (var item in field['options'] ?? []) {
      if (item['value'] is int) {
        DropdownMenuItem<int> dropdownItem = DropdownMenuItem<int>(
          child: Text(item['name']),
          value: item['value'],
        );
        _dropdownItems.add(dropdownItem);
      }
    }

    // When select option type is Channel, Read all channels
    // in local stream  and add in dropdown list.
    if (field['type'] == InputFieldType_Select_Channel) {
      for (Playlist? item
          in AppModel().playlist.playlistsStream.value ?? []) {
        DropdownMenuItem<int> dropdownItem = DropdownMenuItem<int>(
            child: Text(item!.playlistName!), value: item.id);
        _dropdownItems.add(dropdownItem);
      }
    }

    // Get error message;
    String? errorText = validators.selectOptionValidator(
      value: dropdownItems[field['name']],
      field: field,
    );

    // Set initial validation status.
    selectOptionItemsValidationStatus["${field['id']}"] = true;

    // If item is not valid.
    if (field['required'] && errorText != null) {
      selectOptionItemsValidationStatus["${field['id']}"] = false;
    }

    return Padding(
      padding: _styles.paddingTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            field['name'] ?? "",
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          DropdownButton(
            isExpanded: true,
            items: _dropdownItems,
            disabledHint: Container(),
            value: dropdownItems[field['name']],
            onChanged: (dynamic value) {
              if (mounted)
                setState(() {
                  dropdownItems[field['name']] = value;
                  properties!["${field['id']}"]!["propertyValue"] =
                      value.toString();
                  widget.onPropertiesChange(properties);
                });
            },
          ),
          if (errorText != null) Text(errorText, style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget _chooseFileButton({required Map field}) {
    return TextButton(
      onPressed: () {
        List<String> types = [];

        (field['fileTypes'] ?? []).forEach((type) => types.add(type));

        Navigator.of(context)
            .push(AppRoutes.contentPage(selectable: true, fileTypes: types))
            .then((file) {
          if (file != null && file is AssetFile && mounted) {
            setState(() {
              fileNameControllers[field['name']]!.text = file.assetName!;
              properties!["${field['id']}"]!["propertyValue"] = file.assetName;
              widget.onPropertiesChange(properties);
            });
          }
        });
      },
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: _styles.createButtonBorderRadius,
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      child: Text(
        locals.chooseFile.toUpperCase(),
        style: Theme.of(context).primaryTextTheme.titleMedium,
      ),
    );
  }

  Widget copyIcon({required Map field}) {
    return IconButton(
      icon: Icon(Icons.content_copy, color: Theme.of(context).primaryColorDark),
      onPressed: () async {
        if (field['default'] != null)
          await Clipboard.setData(ClipboardData(text: field['default']));
      },
    );
  }
}
