import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/default_fields_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/tags_view/tags_view.dart';
import 'package:flutter/material.dart';

class DefaultFields extends StatefulWidget {
  final Function(int?)? onNotificationTypeChange;
  final Function(int?)? onDisplayTypeChange;
  final Function() nextStep;

  DefaultFields({
    this.onDisplayTypeChange,
    this.onNotificationTypeChange,
    required this.nextStep,
  });

  @override
  _DefaultFieldsState createState() => _DefaultFieldsState();
}

class _DefaultFieldsState extends State<DefaultFields> {
  // Textfield controllers.
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  // Validation message TextStyle.
  final TextStyle _errorMessageStyle = Theme.of(GlobalContext.context)
      .primaryTextTheme
      .titleMedium
      ?.copyWith(color: Theme.of(GlobalContext.context).primaryColorDark) ?? TextStyle(
      color: Theme.of(GlobalContext.context).primaryColorDark);

  // Notification types items.
  List<DropdownMenuItem<int>> typesDropdownMenu = [];

  // Notification Display type items.
  List<DropdownMenuItem<int>> displayTypesDropdownMenu = [];

  // Validator object.
  final SlideFormValidators validators = SlideFormValidators();

  final DefaultFieldsStyles _styles = DefaultFieldsStyles();

  @override
  void initState() {
    _nameController.addListener(() {
      if (mounted) setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: getFields());
  }

  List<Widget> getFields() {
    List<Widget> _children = [
      _nameField(),
      _typesDropdown(),
      _displayTypesDropdown(),
      _tagsView(),
      _buttons(),
    ];

    return _children;
  }

  Widget _buttons() {
    bool nextButtonIsEnabled = false;
    bool _typeExists =
        AppModel().notifications.selectedNotification?.notificationType?.id !=
            null;
    bool _displayTypeExists =
        AppModel().notifications.selectedNotification?.displayType?.id != null;
    bool _nameExists = _nameController.text.trim().isNotEmpty;

    nextButtonIsEnabled = _typeExists && _displayTypeExists && _nameExists;

    return custom.FilledButton(
      title: AppLocalizations().next,
      onTap: nextButtonIsEnabled ? widget.nextStep : null,
    );
  }

  Widget _tagsView() {
    return TagsViewWidget(
      tags: AppModel().notifications.selectedNotification?.tags ?? [],
      onChange: (List? _tags) {
        AppModel().notifications.selectedNotification?.tags = _tags;
      },
      tagsController: _tagsController,
    );
  }

  Widget _nameField() {
    return Container(
      child: TextFormField(
        autovalidateMode: AutovalidateMode.always,
        controller: _nameController,
        decoration: InputDecoration(
          labelText: AppLocalizations().name,
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
        validator: (_) {
          if (_nameController.text.trim().isNotEmpty) {
            AppModel().notifications.selectedNotification?.notificationName =
                _nameController.text;
            return null;
          }
          return AppLocalizations().nameCannotBeEmpty;
        },
      ),
    );
  }

  Widget _typesDropdown() {
    Widget disabledWidget = Container();
    if (AppModel().notifications.notificationTypes != null) {
      List<int?> identifiers = [];
      for (var item
          in AppModel().notifications.notificationTypes.values.toList()) {
        if (item == null) continue;
        identifiers.add(item.id);
        if (AppModel()
                .notifications
                .selectedNotification
                ?.notificationType
                ?.id ==
            item.id) {
          disabledWidget = Text(
            item.name ?? '',
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).disabledColor),
          );
        }
      }

      typesDropdownMenu = AppModel().ui.generateTypesDropdownItems();
    }

    // Get error message;
    String? errorText = validators.selectOptionValidator(
      value:
          AppModel().notifications.selectedNotification?.notificationType?.id,
      field: {'required': true, 'name': AppLocalizations().type},
    );

    return Container(
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppLocalizations().type,
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          DropdownButton(
              value: AppModel()
                  .notifications
                  .selectedNotification
                  ?.notificationType
                  ?.id,
              items: typesDropdownMenu,
              disabledHint: disabledWidget,
              style: Theme.of(context)
                  .primaryTextTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
              underline: Container(
                height: _styles.dropdownUnderlineHeight,
                color: Theme.of(context).colorScheme.secondary,
              ),
              isExpanded: true,
              onChanged: (dynamic _data) {
                bool _exists = AppModel()
                    .notifications
                    .notificationTypes
                    .containsKey(_data);
                if (_exists) {
                  if (widget.onNotificationTypeChange != null) {
                    widget.onNotificationTypeChange!(_data);
                  }
                  AppModel()
                          .notifications
                          .selectedNotification
                          ?.notificationType =
                      AppModel().notifications.notificationTypes[_data];
                }
                FocusScope.of(context).requestFocus(FocusNode());
              }),
          if (errorText != null) Text(errorText, style: _errorMessageStyle)
        ],
      ),
    );
  }

  Widget _displayTypesDropdown() {
    // Get error message;
    String? errorText = validators.selectOptionValidator(
      value: AppModel().notifications.selectedNotification?.displayType?.id,
      field: {'required': true, 'name': AppLocalizations().displayType},
    );

    Widget disabledWidget = Container();
    if (AppModel().notifications.displayTypes != null) {
      List<int?> identifiers = [];
      for (var item in AppModel().notifications.displayTypes.values.toList()) {
        if (item == null) continue;
        identifiers.add(item.id);
        if (AppModel().notifications.selectedNotification?.displayType?.id ==
            item.id) {
          disabledWidget = Text(
            item.typeName!,
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).disabledColor),
          );
        }
      }

      displayTypesDropdownMenu =
          AppModel().ui.generateDisplayTypesDropdownItems();
    }

    return Container(
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppLocalizations().displayAs,
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          DropdownButton(
            value:
                AppModel().notifications.selectedNotification?.displayType?.id,
            items: displayTypesDropdownMenu,
            disabledHint: disabledWidget,
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
            underline: Container(
              height: _styles.dropdownUnderlineHeight,
              color: Theme.of(context).colorScheme.secondary,
            ),
            isExpanded: true,
            onChanged: (dynamic _data) {
              bool _exists =
                  AppModel().notifications.displayTypes.containsKey(_data);
              if (_exists) {
                if (widget.onDisplayTypeChange != null) {
                  widget.onDisplayTypeChange!(_data);
                }
                AppModel().notifications.selectedNotification?.displayType =
                    AppModel().notifications.displayTypes[_data];
              }

              FocusScope.of(context).requestFocus(FocusNode());
            },
          ),
          if (errorText != null) Text(errorText, style: _errorMessageStyle)
        ],
      ),
    );
  }
}
