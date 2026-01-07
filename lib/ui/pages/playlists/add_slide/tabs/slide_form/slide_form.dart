import 'dart:async';
import 'dart:ui';

import 'package:boldcast_v3/model/integration_folder.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/to_next_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/ensure_visible.dart';
import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/integration_resource_helpers.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/slide_form_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/canva_browser.dart';
import 'package:boldcast_v3/ui/widgets/stepper/stepper.dart';

class SlideForm extends StatefulWidget {
  final SlideTypeFull? type;
  final int? playlistId;
  final Function(bool) keyboardIsOpen;

  SlideForm({
    required this.type,
    required this.playlistId,
    required this.keyboardIsOpen,
  });

  @override
  _SlideFormState createState() => _SlideFormState();
}

class _SlideFormState extends State<SlideForm> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Text editing controllers.
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController =
      TextEditingController(text: '60');
  final TextEditingController _tagController = TextEditingController();

  // Error text style.
  TextStyle? errorMessageStyle;

  // Validator object.
  final SlideFormValidators validators = SlideFormValidators();

  // Text field focus nodes.
  final FocusNode _nameFieldFocusNode = FocusNode();
  final FocusNode _durationFieldFocusNode = FocusNode();
  final FocusNode _tagFieldFocusNode = FocusNode();

  // Dynamic values storage objects.
  Map<String?, TextEditingController> inputControllers = {};
  Map<String?, TextEditingController> folderSearchControllers = {};
  Map<String?, TextEditingController> fileNameControllers = {};
  Map<String?, int?> dropdownItems = {};
  Map<String, String> requestValues = {};
  Map<String, Map<String?, Map?>?> multiselectItems = {};
  Map<String, List<Map?>> allMultiselectItems = {};
  Map<String, String>? multiselectOptionItems = {};
  Map<String?, String?> oauthDropdownItems = {};
  Map<String?, bool?> checkboxItems = {};
  Map<String?, DateTime> dateItems = {};
  Map<String?, TimeOfDay> timeItems = {};
  Map<String?, FocusNode> inputNodes = {};
  Map<String, List<OAuthResource>> oAuthDropdowns = {};

  // Dynamic fields selected values.
  Map<String, Map<String, String?>> properties = {};

  // Slide tags list.
  List<String> _tags = [];

  // Loading value.
  bool isLoading = false;

  // App integrations object.
  OAuthConnection? connection;
  List<WorkspaceIntegration?> integrations = [];

  // Select options validation states.
  Map<String, bool> selectOptionItemsValidationStatus = {};
  Map<String, String?> _validationErrors = {};

  /// StreamSubscriptioon objects.
  StreamSubscription? connectionsStreamSubscription;
  StreamSubscription? workspaceIntegrationSubscription;

  // Dynamic Form object's key
  final GlobalKey<FormState> _dynamicFormKey = GlobalKey<FormState>();

  // Required Form object's key
  final GlobalKey<FormState> _requiredFormKey = GlobalKey<FormState>();

  // Initialize Helper object.
  final OAuthIntegrationHelper slideFormHelper = OAuthIntegrationHelper();

  // Current step index.
  int currentStep = 0;

  // Forms Validation statuses.
  bool _requiredFormIsValid = true;
  bool _dynamicFormIsValid = false;

  final SlideFormStyles _styles = SlideFormStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(milliseconds: 100), () {
      if (mounted)
        widget.keyboardIsOpen(MediaQuery.of(context).viewInsets.bottom > 0);
    });
    return GestureDetector(
      onTap: () {
        if (currentStep == 0)
          setState(() =>
              _requiredFormIsValid = _requiredFormKey.currentState!.validate());
        else
          validateDynamicForms(null);
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            body(),
            if (isLoading) Dialogs().showLoading(color: Colors.transparent)
          ],
        ),
      ),
    );
  }

  Widget body() {
    return Column(
      children: <Widget>[
        Expanded(
          child: Column(
            children: [_header(), Expanded(child: _stepper())],
          ),
        ),
      ],
    );
  }

  Widget _stepper() {
    bool needsShowAdvancedSection =
        (widget.type?.advancedInput ?? []).isNotEmpty;
    List<Step> _stepperList = [
      Step(
        title: Text(locals.defaultFields),
        content: Form(
          key: _requiredFormKey,
          child: Column(children: [_requiredFields(), _nextButton()]),
        ),
        isActive: currentStep == 0,
      ),
      Step(
        title: Text(locals.settings),
        content: Form(
          key: _dynamicFormKey,
          child: Column(
            children: [
              _dynamicFields(),
              if (widget.type?.id == 46) _canvaButton(),
              _backButton(),
              !needsShowAdvancedSection ? _createButton() : _nextButton(),
            ],
          ),
        ),
        isActive: currentStep == 1,
      ),
    ];

    if (needsShowAdvancedSection) {
      _stepperList.add(Step(
        title: Text(locals.advanced),
        content: Column(
            children: [_advancedFields(), _backButton(), _createButton()]),
        isActive: currentStep == 2,
      ));
    }

    return CustomStepper(
      type: StepperType.vertical,
      onStepTapped: (_newStep) {
        if (currentStep != _newStep) {
          if (_newStep < currentStep)
            currentStep = _newStep;
          else {
            if (_newStep == 1) {
              _requiredFormIsValid =
                  _requiredFormKey.currentState?.validate() ?? false;
              if (_requiredFormIsValid) currentStep = _newStep;
            } else if (_newStep == 2) {
              _dynamicFormIsValid =
                  _dynamicFormKey.currentState?.validate() ?? false;
              if (_dynamicFormIsValid) currentStep = _newStep;
            }
          }
          setState(() {});
        }
      },
      controlsBuilder: (_, {onStepContinue, onStepCancel}) => Container(),
      currentStep: currentStep,
      steps: _stepperList,
    );
  }

  void nextStep() {
    if (mounted) setState(() => currentStep++);
  }

  void previousStep() {
    if (mounted) setState(() => currentStep--);
  }

  Widget _canvaButton() {
    var canvaMobileUrl =
        '${BoldcastUrls().slides}${BoldcastUrls().canvaMobile}';
    return OutlinedButton.icon(
        icon: ClipOval(
          child: new Image.asset(AppImages.canva,
              fit: BoxFit.contain,
              height: _styles.canvaIconSize,
              width: _styles.canvaIconSize),
        ),
        label: Text(AppLocalizations().designOnCanva),
        onPressed: () async {
          UsersResponse<String> data = await AppModel().auth.getToken();
          String designId = "";
          canvaMobileUrl += '?designId=$designId&token=${data.response}';
          launchCanvaWebview(canvaMobileUrl);
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.black),
        ));
  }

  void launchCanvaWebview(url) {
    // make InAppBrowser object
    CanvaBrowser b = new CanvaBrowser();
    b.setContext(context);

    b.openData(
        data: url,
        options: InAppBrowserClassOptions(
          crossPlatform:
              InAppBrowserOptions(hideToolbarTop: false, hideUrlBar: true),
          inAppWebViewGroupOptions: InAppWebViewGroupOptions(
              crossPlatform: InAppWebViewOptions(
                  //debuggingEnabled: true,
                  //clearCache: true,
                  javaScriptCanOpenWindowsAutomatically: true,
                  userAgent:
                      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/86.0.4240.80 Safari/537.36"),
              android: AndroidInAppWebViewOptions(
                  supportMultipleWindows: true, offscreenPreRaster: true)),
        ));

    b.addJavaScriptHandler("setCanvaAttributes", (msg) {
      String? designId = msg[0];
      String? canvaUrl = msg[1];
      setCanvaFields(designId, canvaUrl);
      b.close();
    });

    b.show();
  }

  void setCanvaFields(String? designId, String? canvaUrl) {
    properties["1"]?["propertyValue"] = designId;
    properties["2"]?["propertyValue"] = canvaUrl;
  }

  Widget _backButton() => custom.FilledButton(
        title: AppLocalizations().back,
        onTap: previousStep,
      );

  Widget _nextButton() {
    return custom.FilledButton(
      title: locals.next,
      onTap: (currentStep == 0 && _requiredFormIsValid) ||
              (currentStep == 1 && _dynamicFormIsValid)
          ? () {
              if (currentStep == 0) {
                _requiredFormIsValid =
                    _requiredFormKey.currentState?.validate() ?? false;
              } else if (currentStep == 1) {
                _dynamicFormIsValid =
                    _dynamicFormKey.currentState?.validate() ?? false;
              }
              if ((_requiredFormIsValid && currentStep == 0) ||
                  (_dynamicFormIsValid && currentStep == 1)) nextStep();
            }
          : null,
    );
  }

  Widget _dynamicFields() {
    return Column(
      children: (widget.type?.inputFields ?? []).map((field) {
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
          case InputFieldType_Checkbox:
            child = dynamicCheckbox(field: field);
            break;
          case InputFieldType_Asset:
            child = dynamicAsset(field: field);
            break;
          case InputFieldType_Date:
            child = dynamicDate(field: field);
            break;
          case InputFieldType_Time:
            child = dynamicTime(field: field);
            break;
          case InputFieldType_Email:
            child = dynamicInputField(field: field);
            break;
          case InputFieldType_OAuthResourceMultiselect:
            child = dynamicMultiselect(field: field, type: widget.type);
            break;
          case InputFieldType_OAuthResource:
            child = dynamicOAuthResourceSelectOption(
                field: field, type: widget.type!);
            break;
          case InputFieldType_OAuth:
            child = dynamicOauthSelectOption(field: field, type: widget.type);
            break;
          case InputFieldType_ClientToken:
            child = clientTokenSelectOption(field: field, type: widget.type);
            break;
          case InputFieldType_OAuthResourceSearch:
            child = folderSearchField(field: field, type: widget.type);
            break;
        }
        return GestureDetector(
          child: child,
          onTap: () => validateDynamicForms(field),
        );
      }).toList(),
    );
  }

  Widget _advancedFields() {
    if ((widget.type?.advancedInput ?? []).isEmpty) return Container();

    return ExpansionTile(
      title: Text(
        locals.advanced,
        style: Theme.of(context)
            .primaryTextTheme
            .titleMedium
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      children: [
        Column(
          children: (widget.type?.advancedInput ?? []).map((field) {
            Widget child = Container();
            switch (field) {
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
              case InputFieldType_Checkbox:
                child = advancedCheckbox(field: field);
                break;
              case InputFieldType_Asset:
                child = dynamicAsset(field: field);
                break;
              case InputFieldType_Date:
                child = dynamicDate(field: field);
                break;
              case InputFieldType_Time:
                child = dynamicTime(field: field);
                break;
              case InputFieldType_OAuthResourceMultiselect:
                child = dynamicMultiselect(field: field, type: widget.type);
                break;
              case InputFieldType_OAuthResource:
                child = dynamicOAuthResourceSelectOption(
                    field: field, type: widget.type!);
                break;
              case InputFieldType_Email:
                child = dynamicInputField(field: field);
                break;
              case InputFieldType_OAuth:
                child =
                    dynamicOauthSelectOption(field: field, type: widget.type);
                break;
              case InputFieldType_OAuthResourceSearch:
                child = folderSearchField(field: field, type: widget.type);
                break;
            }
            return child;
          }).toList(),
        ),
      ],
    );
  }

  Widget clientTokenSelectOption({
    required Map field,
    required SlideTypeFull? type,
  }) {
    if (connection == null) return Container();

    // Get dropdown items.
    List<DropdownMenuItem<String>> dropdownItems =
        slideFormHelper.integrationsToDropdown(
      integrations: integrations,
      type: type,
      field: field,
    );

    // Error text
    String? errorText = _validationErrors["${field['id']}"];

    return Padding(
      padding: _styles.dropdownPaddingTop,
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
            disabledHint: Container(),
            items: dropdownItems,
            value: oauthDropdownItems[field['key']],
            onChanged: (dynamic value) async {
              oauthDropdownItems[field['key']] = value;
              properties["${field['id']}"]?["propertyValue"] = value.toString();
              await _getNextSelectableOrMultiselectField(
                field: field,
                type: widget.type,
              );
              if (mounted) setState(() => validateDynamicForms(field));
            },
          ),
          if (errorText != null) Text(errorText, style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget dynamicOauthSelectOption({
    required Map field,
    required SlideTypeFull? type,
  }) {
    List<String> connectionEmails = [];
    List connectionIds = [];
    List<DropdownMenuItem<String>> _oauthDropdownItems = [];

    // Get connection id and email.
    final Map<dynamic, String> _info =
        slideFormHelper.getConnectonInfo(field: field, type: type);

    connectionEmails = _info.values.toList();
    connectionIds = _info.keys.toList();

    // Get dropdown items.
    _oauthDropdownItems =
        slideFormHelper.identifiersToDropdown(identifiers: connectionEmails);

    String? errorText = _validationErrors["${field['id']}"];

    return Padding(
      padding: _styles.dropdownPaddingTop,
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
            disabledHint: Container(),
            items: _oauthDropdownItems,
            value: oauthDropdownItems[field['key']],
            onChanged: (dynamic value) {
              multiselectItems = {};
              oauthDropdownItems[field['key']] = value;
              clearNextOauthFields(
                field: field,
                type: type,
                nextField:
                    OAuthIntegrationHelper().getNext(field: field, type: type),
              );

              int index = connectionEmails.indexOf(value);
              properties["${field['id']}"]?["propertyValue"] =
                  connectionIds[index].toString();
              requestValues = getFieldsValues(field: field, type: type);

              slideFormHelper
                  .makeFieldRequest(
                      field: field, type: type, values: requestValues)
                  .then((List<OAuthResource> value) {
                var nextField =
                    slideFormHelper.getNext(field: field, type: type);

                if (nextField != null &&
                    nextField['type'] == InputFieldType_OAuthResource) {
                  oAuthDropdowns["${nextField['id']}"] = value;
                }
                validateDynamicForms(field);
                if (mounted) setState(() {});
              });

              if (mounted) setState(() {});
            },
          ),
          if (errorText != null) Text(errorText, style: errorMessageStyle)
        ],
      ),
    );
  }

  void clearNextOauthFields({
    required Map field,
    required Map? nextField,
    required SlideTypeFull? type,
  }) {
    // This part is responsible for emptying or deleting
    // the dropdownbuttons' initial values
    for (var _field in widget.type?.inputFields ?? []) {
      if (_field['id'] != null &&
          nextField?['id'] != null &&
          _field['id'] >= nextField?['id']) {
        if (_field['type'] == InputFieldType_OAuthResourceSearch) {
          folderSearchControllers[_field['key']]?.text = '';
          properties.remove("${_field['id']}");
        } else if (_field['type'] == InputFieldType_OAuthResource) {
          // If type is Office SharePoint, clean next item.
          if (type?.id == 48) {
            oAuthDropdowns["${nextField?['id']}"] = [];
            oauthDropdownItems[nextField?['name']] = null;
          } else {
            oAuthDropdowns["${_field['id']}"] = [];
            oauthDropdownItems[_field['name']] = null;
          }
        }
      }
    }
  }

  void emptyingNextOAuthValues({
    required Map field,
    required SlideTypeFull? type,
    bool clearSelectedField = false,
    bool updateUI = true,
  }) {
    // This part is responsible for emptying or deleting
    // the dropdownbuttons' initial values
    for (var _field in widget.type?.inputFields?.reversed.toList() ?? []) {
      if (_field['id'] == field['id']) {
        if (clearSelectedField) {
          if (_field['type'] == InputFieldType_OAuthResource) {
            oAuthDropdowns["${_field['id']}"] = [];
            oauthDropdownItems[_field['name']] = null;
          } else if (_field['type'] ==
              InputFieldType_OAuthResourceMultiselect) {
            multiselectItems['${_field['id']}'] = {};
          }
        }
        break;
      } else {
        if (_field['type'] == InputFieldType_OAuthResource) {
          oAuthDropdowns["${_field['id']}"] = [];
          oauthDropdownItems[_field['name']] = null;
        } else if (_field['type'] == InputFieldType_OAuthResourceMultiselect) {
          multiselectItems['${_field['id']}'] = {};
        }
      }
    }

    if (mounted) setState(() {});
  }

  Widget dynamicDate({required Map field}) {
    String? date;

    if (dateItems[field['name']] != null) {
      date = DateHelper.ddmmyyyy.format(dateItems[field['name']]!);
    }

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: TextEditingController(
                text: date != null ? date : '',
              ),
              decoration: InputDecoration(
                errorStyle: errorMessageStyle,
              ),
              autovalidateMode: AutovalidateMode.disabled,
              validator: (_) =>
                  validators.dateValidator(date: date, field: field),
              readOnly: true,
            ),
          ),
          Theme(
            data: ThemeData(
              primaryColor: Theme.of(context).scaffoldBackgroundColor,
              colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
            ),
            child: Builder(
              builder: (BuildContext context) {
                return IconButton(
                  icon: Icon(Icons.event),
                  onPressed: () async {
                    DateTime now = DateTime.now();

                    DateTime? selectedDate = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(1970),
                      lastDate: DateTime(2200),
                    );
                    if (selectedDate != null && mounted) {
                      setState(() {
                        dateItems[field['name']] = selectedDate;
                        properties["${field['id']}"]?["propertyValue"] =
                            selectedDate.millisecondsSinceEpoch.toString();
                      });
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget dynamicMultiselect({
    required Map field,
    required SlideTypeFull? type,
  }) {
    if (connection == null) return Container();

    String fieldValue = '';

    multiselectItems['${field['id']}']?.forEach((key, value) {
      if (value != null) {
        if (fieldValue.isEmpty)
          fieldValue += '${value['name']}';
        else
          fieldValue += ', ${value['name']}';
      }
    });

    return InkWell(
      child: AbsorbPointer(
        child: TextFormField(
          readOnly: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          controller: TextEditingController(text: fieldValue),
          validator: (_) =>
              validators.multiselectValidator(fieldValue: _, field: field),
        ),
      ),
      onTap: () async {
        _getNextSelectableOrMultiselectField(field: field, type: type);

        List _multiselectItems = slideFormHelper
            .getCachesOAuthResources(field: field, type: type, values: {});

        if (_multiselectItems.isNotEmpty) {
          String ids = '';
          multiselectItems['${field['id']}'] = await showDialog(
            context: context,
            builder: (_) => MultiselectDialogContent(
              items: _multiselectItems,
              multiselectItems: multiselectItems['${field['id']}'],
            ),
          );
          multiselectItems['${field['id']}']?.forEach((key, value) {
            if (value != null) {
              if (ids.isEmpty)
                ids = '${value['id']}';
              else if (ids.isNotEmpty) ids += ',${value['id']}';
            }
          });
          properties["${field['id']}"]?["propertyValue"] = ids;
        }
        Future.delayed(
            Duration(milliseconds: 100), () => validateDynamicForms(field));
        if (mounted) setState(() {});
      },
    );
  }

  Widget dynamicTime({required Map field}) {
    String? time;
    TimeOfDay? timeOfDay = timeItems[field['name']];

    if (timeOfDay != null) {
      String dayPeriod = timeOfDay.period == DayPeriod.am ? 'AM' : 'PM';
      time = "${timeOfDay.hour}:${timeOfDay.minute}  $dayPeriod";
    }

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormField(
                controller:
                    TextEditingController(text: time != null ? time : ''),
                readOnly: true,
                decoration: InputDecoration(errorStyle: errorMessageStyle),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (_) =>
                    validators.timeValidator(time: time, field: field)),
          ),
          Theme(
            data: ThemeData(
              primaryColor: Theme.of(context).scaffoldBackgroundColor,
              colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
            ),
            child: Builder(
              builder: (BuildContext context) {
                return IconButton(
                  icon: Icon(Icons.timer),
                  onPressed: () async {
                    final TimeOfDay? selectedTime = await showTimePicker(
                      context: context,
                      initialTime: timeItems[field['name']] ?? TimeOfDay.now(),
                    );
                    if (selectedTime != null && mounted) {
                      setState(() {
                        int seconds = Duration(
                          hours: selectedTime.hour,
                          minutes: selectedTime.minute,
                        ).inSeconds;

                        timeItems[field['name']] = selectedTime;

                        properties["${field['id']}"]?["propertyValue"] =
                            seconds.toString();
                      });
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget dynamicAsset({required Map field}) {
    if (!fileNameControllers.containsKey(field['name'])) {
      fileNameControllers[field['name']] = TextEditingController();
    }

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Column(
        children: [
          Padding(
            padding: _styles.textFieldDescritionPadding,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    field['description'],
                    textAlign: TextAlign.start,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                    autovalidateMode: AutovalidateMode.disabled,
                    controller: fileNameControllers[field['name']],
                    readOnly: true,
                    decoration: InputDecoration(
                      errorStyle: errorMessageStyle,
                      suffixIcon: GestureDetector(
                        child: Icon(Icons.clear),
                        onTap: () {
                          fileNameControllers[field['name']]!.text = '';
                          properties["${field['id']}"]?["propertyValue"] = null;
                          if (mounted)
                            setState(() => _validateDynamicTextFields());
                        },
                      ),
                    ),
                    validator: (_) => validators.assetValidator(
                        field: field,
                        text: fileNameControllers[field['name']]?.text)),
              ),
              _chooseFileButton(field: field),
            ],
          ),
        ],
      ),
    );
  }

  Widget dynamicCheckbox({required Map field}) {
    if (checkboxItems[field['name']] == null) {
      checkboxItems[field['name']] = field['default'];
    }
    properties["${field['id']}"]?["propertyValue"] =
        checkboxItems[field['name']].toString();

    return CheckboxListTile(
      value: checkboxItems[field['name']] ?? false,
      activeColor: Theme.of(context).primaryColor,
      isThreeLine: false,
      title: Text(field['name']),
      onChanged: (bool? status) {
        checkboxItems[field['name']] = status;
        properties["${field['id']}"]?["propertyValue"] = status.toString();
        if (mounted) setState(() {});
      },
    );
  }

  Widget advancedCheckbox({required Map field}) {
    if (checkboxItems[field['name']] == null) {
      checkboxItems[field['name']] = field['default'];
    }
    properties["${field['id']}"]?["propertyValue"] =
        checkboxItems[field['name']].toString();
    return CheckboxListTile(
      value: checkboxItems[field['name']],
      activeColor: Theme.of(context).primaryColor,
      isThreeLine: false,
      title: Text(field['description'] ?? field['name']),
      onChanged: (bool? status) {
        checkboxItems[field['name']] = status;
        properties["${field['id']}"]?["propertyValue"] = status.toString();
        if (mounted) setState(() {});
      },
    );
  }

  void _validateDynamicTextFields({bool updateUi = true}) {
    _dynamicFormIsValid = _dynamicFormKey.currentState?.validate() ?? false;
    if (updateUi) setState(() {});
  }

  void validateDynamicForms(Map? type) {
    List _types = widget.type?.inputFields ?? [];
    if (type != null) _types = [type];
    for (var field in _types) {
      switch (field['type']) {
        case InputFieldType_Text:
          _validateDynamicTextFields();
          break;
        case InputFieldType_Number:
          _validateDynamicTextFields();
          break;
        case InputFieldType_Textarea:
          _validateDynamicTextFields();
          break;
        case InputFieldType_Select:
          _validateDynamicTextFields(updateUi: false);
          _validationErrors["${field['id']}"] =
              validators.selectOptionValidator(
            value: dropdownItems[field['name']],
            field: field,
          );
          break;
        case InputFieldType_Checkbox:
          break;
        case InputFieldType_Asset:
          _validateDynamicTextFields();
          break;
        case InputFieldType_Date:
          _validateDynamicTextFields();
          break;
        case InputFieldType_Time:
          _validateDynamicTextFields();
          break;
        case InputFieldType_OAuthResourceMultiselect:
          _validateDynamicTextFields();
          break;
        case InputFieldType_OAuthResource:
          _validateDynamicTextFields(updateUi: false);
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            text: oauthDropdownItems[field['name']],
            field: field,
          );
          break;
        case InputFieldType_Email:
          _validateDynamicTextFields();
          break;
        case InputFieldType_OAuth:
          _validateDynamicTextFields(updateUi: false);
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            field: field,
            text: oauthDropdownItems[field['key']],
          );
          break;
        case InputFieldType_ClientToken:
          _validateDynamicTextFields(updateUi: false);
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            field: field,
            text: oauthDropdownItems[field['key']],
          );
          break;
        case InputFieldType_OAuthResourceSearch:
          _validateDynamicTextFields(updateUi: false);
          _validationErrors["${field['id']}"] = validators.oauthSearchValidator(
            field: field,
            text: folderSearchControllers[field['key']]?.text ?? '',
          );
          break;
      }
    }
    if (mounted) setState(() {});
  }

  Widget dynamicSelectOption({required Map field}) {
    List<DropdownMenuItem<int>> _dropdownItems = [];

    // Get dropdown option list.
    for (var item in field['options']) {
      if (item['value'] is int) {
        DropdownMenuItem<int> dropdownItem = DropdownMenuItem<int>(
          child: Text(item['name']),
          value: item['value'],
        );
        _dropdownItems.add(dropdownItem);
      }
    }

    // Get error message;
    String? errorText = _validationErrors["${field['id']}"];

    // Set initial validation status.
    selectOptionItemsValidationStatus["${field['id']}"] = true;

    // If item is not valid.
    if (field['required'] && errorText != null) {
      selectOptionItemsValidationStatus["${field['id']}"] = false;
    }

    return Padding(
      padding: _styles.dropdownPaddingTop,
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
              dropdownItems[field['name']] = value;
              properties["${field['id']}"]?["propertyValue"] = value.toString();

              validateDynamicForms(field);
              _getNextSelectableOrMultiselectField(
                field: field,
                type: widget.type,
              );
              if (mounted) setState(() {});
            },
          ),
          if (errorText?.isNotEmpty ?? false)
            Text(errorText ?? '', style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget dynamicOAuthResourceSelectOption({
    required Map field,
    required SlideTypeFull type,
  }) {
    // Get error message;
    String? errorText = _validationErrors["${field['id']}"] ?? '';

    // Set initial validation status.
    selectOptionItemsValidationStatus["${field['id']}"] = true;

    // If item is not valid.
    if (field['required'] && errorText.isNotEmpty) {
      selectOptionItemsValidationStatus["${field['id']}"] = false;
    }

    // populate dropdown items
    List<DropdownMenuItem<String>> _dropdownItems = [];

    try {
      _dropdownItems = OAuthIntegrationHelper().resourcesToDropdown(
        resources: oAuthDropdowns["${field['id']}"],
      );
    } catch (e) {
      debugPrint('$e');
    }

    return Padding(
      padding: _styles.dropdownPaddingTop,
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
            value: oauthDropdownItems[field['name']],
            onChanged: (dynamic value) async {
              oauthDropdownItems[field['name']] = value;
              properties["${field['id']}"]?["propertyValue"] = value.toString();

              emptyingNextOAuthValues(field: field, type: type);
              validateDynamicForms(field);
              await _getNextSelectableOrMultiselectField(
                field: field,
                type: type,
              );
              Map<dynamic, dynamic>? _nextField =
                  slideFormHelper.getNext(field: field, type: type);

              if (_nextField?['type'] ==
                  InputFieldType_OAuthResourceMultiselect) {
                await _getNextSelectableOrMultiselectField(
                  field: _nextField!,
                  type: type,
                );
              }
              if (mounted) setState(() {});
            },
          ),
          if (errorText.isNotEmpty) Text(errorText, style: errorMessageStyle)
        ],
      ),
    );
  }

  Map<String, String> getFieldsValues({
    required Map field,
    required SlideTypeFull? type,
  }) {
    String? _selectedValue = properties["${field['id']}"]?['propertyValue'];
    requestValues['${field['key']}'] = _selectedValue ?? '';
    return requestValues;
  }

  Future _getNextSelectableOrMultiselectField({
    required Map field,
    required SlideTypeFull? type,
  }) async {
    getFieldsValues(field: field, type: type);

    // Get recources by field.
    List<OAuthResource> _resources = await slideFormHelper.makeFieldRequest(
        field: field, type: type, values: requestValues);

    // Get selected type value.
    String? _selectedTypeValue = requestValues['${field['key']}'] ??
        properties["${field['id']}"]?['propertyValue'];

    // Get next field.
    var nextField = slideFormHelper.getNext(
      field: field,
      type: type,
      selectedValues: requestValues,
    );

    try {
      clearNextOauthFields(field: field, nextField: nextField, type: type);

      // When field is OAuth_Resource or ClientToken,
      // add resources in oAuthDropdowns list.
      if (nextField != null &&
          (field['type'] == InputFieldType_OAuthResource ||
              field['type'] == InputFieldType_ClientToken)) {
        oAuthDropdowns["${nextField['id']}"] = _resources;
      }
      // When field is Select, add resources in oAuthDropdowns list.
      else if (nextField?['type'] == InputFieldType_OAuthResource &&
              field['type'] == InputFieldType_Select ||
          field['type'] == InputFieldType_OAuthResourceSearch) {
        oAuthDropdowns["${nextField?['id']}"] = _resources;
      }
    } catch (e) {
      debugPrint("$e");
    }
    if (mounted) setState(() {});
  }

  Widget folderSearchField({
    required Map field,
    required SlideTypeFull? type,
  }) {
    folderSearchControllers[field['key']] ??=
        TextEditingController(text: field['default'] ?? '');

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Column(children: [
        Padding(
          padding: _styles.textFieldDescritionPadding,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  field['description'],
                  textAlign: TextAlign.start,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .titleLarge
                      ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                autovalidateMode: AutovalidateMode.disabled,
                controller: folderSearchControllers[field['key']],
                maxLines: field['type'] == InputFieldType_Textarea ? 3 : 1,
                minLines: 1,
                decoration: InputDecoration(errorStyle: errorMessageStyle),
                enabled: false,
                onChanged: (_) => validateDynamicForms(field),
                validator: (_) {
                  properties["${field['id']}"] ??= {};
                  properties["${field['id']}"]?["propertyValue"] =
                      folderSearchControllers[field['key']]!.text;
                  return validators.inputValidator(
                    text: folderSearchControllers[field['key']]!.text,
                    field: field,
                  );
                },
              ),
            ),
            _styles.folderSearchDivider,
            _searchFolderButton(field: field),
          ],
        ),
      ]),
    );
  }

  Widget _searchFolderButton({required Map field}) => MaterialButton(
        onPressed: () async {
          getFieldsValues(field: field, type: widget.type);

          final String url = ToNextField().getNextFieldUrl(
                field: field,
                type: widget.type,
                selectedValues: requestValues,
                initialUrl: field['from'],
              ) ??
              '';

          final selectedFolder = await Navigator.of(context).push(
            AppRoutes.integrationFolder(
              slide: widget.type!,
              field: field,
              url: url,
            ),
          );

          if (selectedFolder is IntegrationFolder &&
              selectedFolder.id != null) {
            folderSearchControllers[field['key']] ?? TextEditingController();
            folderSearchControllers[field['key']]!.text =
                selectedFolder.name ?? '';
            properties["${field['id']}"]?["propertyValue"] =
                Uri.encodeComponent(selectedFolder.id!);

            await _getNextSelectableOrMultiselectField(
              field: field,
              type: widget.type,
            );
          }

          validateDynamicForms(field);
        },
        shape: RoundedRectangleBorder(
            borderRadius: _styles.actionButtonBorderRadius),
        color: Theme.of(context).primaryColor,
        child: Text(
          locals.search.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleMedium,
        ),
      );

  Widget dynamicInputField({required Map field}) {
    if (inputControllers[field['name']] == null) {
      if (field['default'] != null && field['default'] is num) {
        inputControllers[field['name']] =
            TextEditingController(text: field['default'].toString());
      } else {
        inputControllers[field['name']] =
            TextEditingController(text: field['default']);
      }
      inputNodes[field['name']] = FocusNode();
    }
    return EnsureVisibleWhenFocused(
      focusNode: FocusNode(),
      child: Column(children: [
        Padding(
          padding: _styles.textFieldDescritionPadding,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  field['description'],
                  textAlign: TextAlign.start,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .titleLarge
                      ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
                ),
              ),
            ],
          ),
        ),
        TextFormField(
          autovalidateMode: AutovalidateMode.disabled,
          controller: inputControllers[field['name']],
          maxLines: field['type'] == InputFieldType_Textarea ? 3 : 1,
          minLines: 1,
          decoration: InputDecoration(
            errorStyle: errorMessageStyle,
            suffix: field['type'] == InputFieldType_Email
                ? copyIcon(field: field)
                : Container(height: .0, width: .0),
          ),
          readOnly: field['disabled'] ?? false,
          keyboardType: field['type'] == InputFieldType_Number
              ? TextInputType.number
              : TextInputType.text,
          onChanged: (_) => validateDynamicForms(field),
          validator: (_) {
            properties["${field['id']}"]?["propertyValue"] =
                inputControllers[field['name']]!.text;

            String? message = validators.inputValidator(
              text: inputControllers[field['name']]!.text,
              field: field,
            );
            if (message != null && field['type'] != InputFieldType_Textarea) {
              inputControllers[field['name']]?.clear();
            }
            return message;
          },
        ),
      ]),
    );
  }

  Widget _chooseFileButton({required Map field}) => MaterialButton(
        onPressed: () {
          List<String> types = [];
          (field['fileTypes'] ?? []).forEach((type) => types.add(type));
          Navigator.of(context)
              .push(AppRoutes.contentPage(selectable: true, fileTypes: types))
              .then((file) {
            if (file != null && file is AssetFile && mounted) {
              fileNameControllers[field['name']]!.text = file.assetName!;
              properties["${field['id']}"]?["propertyValue"] = file.assetName;
              setState(() => validateDynamicForms(field));
            }
          });
        },
        shape: RoundedRectangleBorder(
          borderRadius: _styles.actionButtonBorderRadius,
        ),
        color: Theme.of(context).primaryColor,
        child: Text(
          locals.chooseFile.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleMedium,
        ),
      );

  Widget copyIcon({required Map field}) => IconButton(
        icon:
            Icon(Icons.content_copy, color: Theme.of(context).primaryColorDark),
        onPressed: () async {
          if (field['default'] != null)
            await Clipboard.setData(ClipboardData(text: field['default']));
        },
      );

  Widget _createButton() {
    List<String?> _errors = _validationErrors.values.toList();

    try {
      _errors.remove('');
      _errors.removeWhere((value) => value == null);
    } catch (e) {}

    return Container(
      margin: _styles.createButtonVerticalMargin,
      child: MaterialButton(
        disabledColor: Theme.of(context).colorScheme.secondary,
        onPressed: _dynamicFormIsValid && _errors.isEmpty
            ? () async {
                validateDynamicForms(null);
                if (!_requiredFormIsValid) {
                  _requiredFormIsValid =
                      _requiredFormKey.currentState?.validate() ?? false;
                  setState(() {});
                  if (!_requiredFormIsValid) return;
                }
                _errors = _validationErrors.values.toList();
                try {
                  _errors.remove('');
                  _errors.removeWhere((value) => value == null);
                } catch (e) {}

                bool formIsValid = _requiredFormIsValid &&
                    _dynamicFormIsValid &&
                    _errors.isEmpty &&
                    !selectOptionItemsValidationStatus.values.contains(false);

                if (!formIsValid) return;
                if (mounted) setState(() => isLoading = true);
                int? durationInSeconds = int.tryParse(_durationController.text);
                bool _added = await AppModel().slide.addSlide(
                      slideName: _nameController.text,
                      properties: properties,
                      durationInSeconds: durationInSeconds,
                      slideTypeId: widget.type!.id,
                      playlistId: widget.playlistId,
                      tags: _tags,
                    );
                if (mounted) setState(() => isLoading = false);
                if (_added) {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                }
              }
            : null,
        padding: _styles.createButtonPadding,
        shape: RoundedRectangleBorder(
            borderRadius: _styles.actionButtonBorderRadius),
        color: Theme.of(context).primaryColor,
        child: Text(
          locals.create.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
    );
  }

  Widget _requiredFields() {
    return Container(
      margin: _styles.fieldsMarginTop,
      child: Column(
        children: <Widget>[_nameField(), _durationField(), _tagsView()],
      ),
    );
  }

  Widget _tagsView() {
    return Column(
      children: <Widget>[
        Container(
          margin: _styles.tagsSectionMarginVertical,
          child: Wrap(
            spacing: _styles.tagsSpacing,
            runSpacing: _styles.tagsSpacing,
            alignment: WrapAlignment.start,
            children: _tags.map((_tag) {
              return Container(
                padding: _styles.actionChipPaddingHorizontal,
                decoration: BoxDecoration(
                    color: Theme.of(context).primaryColorDark,
                    borderRadius: _styles.actionButtonBorderRadius),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        _tag.toString(),
                        maxLines: _styles.tagActionButtonMaxLine,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .primaryTextTheme
                            .titleMedium
                            ?.copyWith(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor),
                      ),
                    ),
                    Padding(
                      padding: _styles.actionButtonRemoveIconPaddingLeft,
                      child: GestureDetector(
                        child: Icon(
                          Icons.highlight_off,
                          color: Theme.of(context).scaffoldBackgroundColor,
                        ),
                        onTap: () => setState(() => _tags.remove(_tag)),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        _addTag(),
      ],
    );
  }

  Widget _addTag() {
    return TextFormField(
      controller: _tagController,
      focusNode: _tagFieldFocusNode,
      decoration: InputDecoration(
        labelText: locals.slideTags,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        suffix: GestureDetector(
          child: const Icon(Icons.add),
          onTap: () {
            if (_tagController.text.trim().isNotEmpty &&
                !_tags.contains(_tagController.text) &&
                mounted) {
              setState(() => _tags.add(_tagController.text));
            }
            _tagController.clear();
          },
        ),
      ),
    );
  }

  Widget _nameField() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.disabled,
      controller: _nameController,
      focusNode: _nameFieldFocusNode,
      decoration: InputDecoration(
        errorStyle: errorMessageStyle,
        labelText: locals.name,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      onChanged: (_) {
        if (mounted) setState(() {});
      },
      validator: (_) => _nameController.text.trim().isNotEmpty
          ? null
          : locals.slideNameCannotBeEmpty,
    );
  }

  Widget _durationField() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.disabled,
      controller: _durationController,
      focusNode: _durationFieldFocusNode,
      decoration: InputDecoration(
        errorStyle: errorMessageStyle,
        labelText: locals.timeInSeconds,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      keyboardType: TextInputType.number,
      onChanged: (_) {
        if (mounted) setState(() {});
      },
      validator: (_) {
        String? message =
            validators.slideDurationValidator(text: _durationController.text);
        if (message != null) _durationController.clear();
        return message;
      },
    );
  }

  Widget _header() {
    return Column(
      children: <Widget>[
        Padding(
          padding: _styles.titleVerticalPadding,
          child: Text(
            locals.newSlide,
            textAlign: TextAlign.center,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
        ),
        Padding(
          padding: _styles.headerInfoSectionPaddingBottom,
          child: Row(
            children: <Widget>[
              Container(
                width: MediaQuery.of(context).size.width *
                    _styles.headerImageSizeFactor,
                height: MediaQuery.of(context).size.width *
                    _styles.headerImageSizeFactor,
                child: CachedNetworkImage(
                  imageUrl: '${BoldcastUrls().baseUrl}${widget.type?.icon}',
                  httpHeaders: {'Authorization': ApiHeaders.authorization},
                ),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  child: Column(
                    children: <Widget>[
                      Text(
                        widget.type?.name ?? '',
                        style: Theme.of(context)
                            .primaryTextTheme
                            .titleMedium
                            ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_BOLD),
                      ),
                      Text(
                        locals.apps,
                        style: Theme.of(context).primaryTextTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  @override
  void didChangeDependencies() {
    errorMessageStyle = Theme.of(context)
        .primaryTextTheme
        .titleMedium
        ?.copyWith(color: Theme.of(context).primaryColorDark);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _durationController.dispose();
    inputControllers.forEach((_key, _value) => _value.dispose());
    folderSearchControllers.forEach((_key, _value) => _value.dispose());
    fileNameControllers.forEach((_key, _value) => _value.dispose());
    connectionsStreamSubscription?.cancel();
    workspaceIntegrationSubscription?.cancel();
    super.dispose();
  }

  // Function for initialize variables and set initial values.
  void init() {
    widget.type?.tags?.map((tag) => _tags.add('$tag'));
    _nameController.text = widget.type?.name ?? '';
    List<bool> _requiredFields = [];
    widget.type!.inputFields!.forEach((field) {
      properties["${field['id']}"] = {};
      properties["${field['id']}"]?["propertyValue"] = null;
      if (field['default']?.toString().isEmpty ?? true) {
        _requiredFields.add(field['required']);
      }
    });

    _dynamicFormIsValid = !_requiredFields.contains(true);

    widget.type!.advancedInput!.forEach((field) {
      properties["${field['id']}"] = {};
      properties["${field['id']}"]?["propertyValue"] = null;
    });

    connectionsStreamSubscription =
        AppModel().workspaces.connections.listen((_connection) {
      if (mounted) setState(() => connection = _connection);
    });

    workspaceIntegrationSubscription =
        AppModel().integrations.integrationsStream.listen((_integrations) {
      if (mounted) setState(() => integrations = _integrations);
    });

    WidgetsBinding.instance!
        .addPostFrameCallback((timeStamp) => setState(() {}));
  }
}

class MultiselectDialogContent extends StatefulWidget {
  final List items;
  Map<String?, Map?>? multiselectItems = {};

  MultiselectDialogContent({
    required this.items,
    this.multiselectItems,
  });

  @override
  _MultiselectDialogContentState createState() =>
      _MultiselectDialogContentState();
}

class _MultiselectDialogContentState extends State<MultiselectDialogContent> {
  Map<String?, Map?> multiselectItems = {};

  @override
  void initState() {
    super.initState();
    (widget.multiselectItems ?? {})
        .forEach((key, value) => multiselectItems[key] = value);
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: widget.items.map((item) {
            return CheckboxListTile(
              value: multiselectItems[item['id']] != null ? true : false,
              title: Text(item['name']),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() => multiselectItems[item['id']] = item);
                } else if (!status && mounted) {
                  setState(() => multiselectItems.remove(item['id']));
                }
              },
            );
          }).toList(),
        ),
        Container(
          padding: SlideFormStyles().multiselectDialogPaddingVertical,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.cancel),
                onPressed: () {
                  Navigator.of(context).pop(widget.multiselectItems);
                },
              ),
              MaterialButton(
                  child: Text(AppLocalizations.of(context)!.save),
                  onPressed: () => Navigator.of(context).pop(multiselectItems)),
            ],
          ),
        )
      ],
    );
  }
}
