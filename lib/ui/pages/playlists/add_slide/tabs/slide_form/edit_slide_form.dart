import 'dart:async';

import 'package:boldcast_v3/model/integration_folder.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/to_next_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/integration_resource_helpers.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/stepper/stepper.dart';
import 'package:boldcast_v3/ui/widgets/canva_browser.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/slide_form_styles.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';

class EditSlideForm extends StatefulWidget {
  final SlideTypeFull? type;
  final int? playlistId;
  final Slide? slide;
  final Function(bool) keyboardIsOpen;

  EditSlideForm({
    required this.type,
    required this.playlistId,
    required this.slide,
    required this.keyboardIsOpen,
  });

  @override
  _EditSlideFormState createState() => _EditSlideFormState();
}

class _EditSlideFormState extends State<EditSlideForm> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Text editing controllers.
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();

  // Error text style.
  late TextStyle errorMessageStyle;

  final String _js = '''
  if (!window.flutter_inappwebview.callHandler) {
      window.flutter_inappwebview.callHandler = function () {
          var _callHandlerID = setTimeout(function () { });
          window.flutter_inappwebview._callHandler(arguments[0], _callHandlerID, JSON.stringify(Array.prototype.slice.call(arguments, 1)));
          return new Promise(function (resolve, reject) {
              window.flutter_inappwebview[_callHandlerID] = resolve;
          });
      };
  }
  ''';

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
  Map<String?, List?> selectedMultiselectItems = {};
  Map<String?, String?> multiselectOptionItems = {};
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

  String? oAuthConnectionId;

  // App integrations object.
  OAuthConnection? connection;
  List<WorkspaceIntegration?> integrations = [];

  // Select options validation states.
  Map<String, bool> selectOptionItemsValidationStatus = {};
  Map<String, String?> _validationErrors = {};

  /// StreamSubscriptioon objects.
  late StreamSubscription connectionsStreamSubscription;
  late StreamSubscription workspaceIntegrationSubscription;

  // Dynamic Form object's key
  final GlobalKey<FormState> _dynamicFormKey = GlobalKey<FormState>();

  // Required Form object's key
  final GlobalKey<FormState> _requiredFormKey = GlobalKey<FormState>();

  // Initialize Helper object.
  final OAuthIntegrationHelper slideFormHelper = OAuthIntegrationHelper();

  // Current step index.
  int currentStep = 0;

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
    return Stack(
      children: <Widget>[
        body(),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
      ],
    );
  }

  Widget body() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (mounted)
        widget.keyboardIsOpen(MediaQuery.of(context).viewInsets.bottom > 0);
    });
    return GestureDetector(
      onTap: () {
        if (currentStep == 0)
          setState(() => _requiredFormIsValid =
              _requiredFormKey.currentState?.validate() ?? false);
        else
          validateDynamicForms(null);
        FocusScope.of(context).unfocus();
      },
      child: Column(
        children: <Widget>[
          Expanded(
            child: Column(
              children: [_header(), Expanded(child: _stepper())],
            ),
          ),
        ],
      ),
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
                !needsShowAdvancedSection ? _updateButton() : _nextButton(),
              ],
            )),
        isActive: currentStep == 1,
      ),
    ];

    if (needsShowAdvancedSection) {
      _stepperList.add(Step(
        title: Text(locals.advanced),
        content: Column(children: [
          _advancedFields(),
          _backButton(),
          _updateButton(),
        ]),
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
      controlsBuilder: (context, {onStepContinue, onStepCancel}) => Container(),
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
          Map? property = widget.slide!.properties!["1"];
          String? designId = "";
          if (property != null) designId = property["propertyValue"];
          String canvaMobileUrl =
              '${BoldcastUrls().slides}${BoldcastUrls().canvaMobile}';
          canvaMobileUrl += '?designId=$designId&token=${data.response}';
          launchCanvaWebview(canvaMobileUrl);
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.black),
        ));
  }

  void launchCanvaWebview(url) {
    // make InAppBrowser object
    final CanvaBrowser b = new CanvaBrowser();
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
    properties["1"]!["propertyValue"] = designId;
    properties["2"]!["propertyValue"] = canvaUrl;
  }

  Widget _backButton() => custom.FilledButton(
        title: locals.back,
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
              setState(() {});
              if ((_requiredFormIsValid && currentStep == 0) ||
                  (_dynamicFormIsValid && currentStep == 1)) nextStep();
            }
          : null,
    );
  }

  Widget _advancedFields() {
    if ((widget.type?.advancedInput ?? []).isEmpty) return Container();
    return Column(
      children: (widget.type?.advancedInput ?? []).map((field) {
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
          case InputFieldType_Email:
            child = dynamicInputField(field: field);
            break;
          case InputFieldType_OAuth:
            child = dynamicOauthSelectOption(field: field);
            break;
          case InputFieldType_ClientToken:
            child = clientTokenSelectOption(field: field, type: widget.type);
            break;
          case InputFieldType_OAuthResourceSearch:
            child = folderSearchField(field: field, type: widget.type);
            break;
        }
        return child;
      }).toList(),
    );
  }

  Widget _dynamicFields() {
    return Column(
      children: widget.type!.inputFields!.map((field) {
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
          case InputFieldType_OAuth:
            child = dynamicOauthSelectOption(field: field);
            break;
          case InputFieldType_OAuthResourceMultiselect:
            child = dynamicMultiselect(field: field, type: widget.type);
            break;
          case InputFieldType_OAuthResource:
            child = dynamicOAuthResourceSelectOption(
                field: field, type: widget.type);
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

    // error text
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
              properties["${field['id']}"]!["propertyValue"] = value.toString();
              validateDynamicForms(field);
              await _getNextSelectableOrMultiselectField(
                field: field,
                type: widget.type,
              );
              if (mounted) setState(() {});
            },
          ),
          if (errorText?.isNotEmpty ?? false)
            Text(errorText!, style: errorMessageStyle)
        ],
      ),
    );
  }

  Future _getNextSelectableOrMultiselectField({
    required Map field,
    required SlideTypeFull? type,
  }) async {
    final Map<String, String> _values =
        getFieldsValues(field: field, type: type);

    // Get recources by field.
    final List<OAuthResource> _resources = await slideFormHelper
        .makeFieldRequest(field: field, type: type, values: requestValues);

    // Get selected type value.
    String? _selectedTypeValue = _values[field['id']];

    // If type is PowerBi, get selected type.
    if (field['type'] == InputFieldType_Select &&
        widget.type?.id == 19 &&
        field['id'] == 10) _selectedTypeValue = _values[3];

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

  int _nextFieldRequestCount = 0;

  void clearNextOauthFields({
    required Map field,
    required Map? nextField,
    required SlideTypeFull? type,
  }) {
    // This part is responsible for emptying or deleting
    // the dropdownbuttons' initial values
    for (var _field in widget.type?.inputFields ?? []) {
      if (_field['id'] != null && nextField?['id'] != null) {
        if (_field['id'] >= nextField?['id']) {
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
    if (nextField != null) {
      Map? _nextField = slideFormHelper.getNext(
        field: nextField,
        type: type,
        selectedValues: requestValues,
      );
      if (_nextField != null && _nextFieldRequestCount <= 1000) {
        _nextFieldRequestCount++;
        clearNextOauthFields(
            field: nextField, type: type, nextField: _nextField);
      }
    }
  }

  Widget dynamicOAuthResourceSelectOption({
    Map? field,
    SlideTypeFull? type,
  }) {
    if (field == null || type == null) return Container();

    // Get error message;
    String? errorText = _validationErrors["${field['id']}"] ?? '';

    // Set initial validation status.
    selectOptionItemsValidationStatus["${field['id']}"] = true;

    // If item is not valid.
    if (field['required'] && errorText.isNotEmpty) {
      selectOptionItemsValidationStatus["${field['id']}"] = false;
    }

    // Populate dropdown items
    List<DropdownMenuItem<String>> _dropdownItems = [];

    try {
      _dropdownItems = OAuthIntegrationHelper().resourcesToDropdown(
        resources: oAuthDropdowns["${field['id']}"],
      );
    } catch (e) {
      debugPrint('$e');
    }

    // Check droppdown id existing or not.
    bool _itemNonExists = true;
    for (DropdownMenuItem<String> item in _dropdownItems) {
      if (item.value == oauthDropdownItems["${field['id']}"]) {
        _itemNonExists = false;
        break;
      }
    }

    return Padding(
      padding: _styles.dropdownPaddingTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            field['description'] ?? '',
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          DropdownButton(
            isExpanded: true,
            items: _dropdownItems,
            disabledHint: Container(),
            value: _itemNonExists ? null : oauthDropdownItems["${field['id']}"],
            onChanged: (dynamic value) async {
              oauthDropdownItems["${field['id']}"] = value;
              properties["${field['id']}"]?["propertyValue"] = value.toString();

              Map<dynamic, dynamic>? _nextField = slideFormHelper.getNext(
                field: field,
                type: type,
                selectedValues: requestValues,
              );

              // Emptying next field.
              emptyingNextOAuthValues(field: field, type: type);
              validateDynamicForms(field);

              await _getNextSelectableOrMultiselectField(
                field: field,
                type: type,
              ).timeout(Duration(seconds: 7));

              if (_nextField?['type'] ==
                  InputFieldType_OAuthResourceMultiselect) {
                await _getNextSelectableOrMultiselectField(
                  field: _nextField!,
                  type: type,
                ).timeout(Duration(seconds: 7));
              }

              if (mounted) setState(() {});
            },
          ),
          if (errorText.isNotEmpty) Text(errorText, style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget dynamicOauthSelectOption({required Map field}) {
    if (connection == null) return Container();

    final Map<dynamic, String> _info =
        slideFormHelper.getConnectonInfo(field: field, type: widget.type);

    // List<String> connectionEmails = _info.values.toList();
    List connectionIds = _info.keys.toList();

    // Get dropdown items.
    List<DropdownMenuItem<String>> _oauthDropdownItems =
        slideFormHelper.mapToDropdown(identifiers: _info);

    String? errorText = _validationErrors["${field['id']}"];

    // Check droppdown id existing or not.
    bool _itemNonExists = true;
    for (DropdownMenuItem<String> item in _oauthDropdownItems) {
      if (item.value == oauthDropdownItems["${field['id']}"]) {
        _itemNonExists = false;
        break;
      }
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
            disabledHint: Container(),
            items: _oauthDropdownItems,
            value: _itemNonExists ? null : oauthDropdownItems["${field['id']}"],
            onChanged: (dynamic value) {
              clearNextOauthFields(
                field: field,
                type: widget.type,
                nextField: slideFormHelper.getNext(
                  field: field,
                  type: widget.type,
                  selectedValues: requestValues,
                ),
              );

              selectedMultiselectItems = {};
              oauthDropdownItems["${field['id']}"] = value;
              oAuthConnectionId = value;
              validateDynamicForms(field);
              int index = connectionIds.indexOf(value.toString());
              if (index == -1)
                index = connectionIds.indexOf(int.tryParse(value));
              properties["${field['id']}"]!["propertyValue"] =
                  connectionIds[index].toString();
              requestValues = getFieldsValues(field: field, type: widget.type);
              slideFormHelper
                  .makeFieldRequest(
                      field: field, type: widget.type, values: requestValues)
                  .then((List<OAuthResource> value) {
                var nextField = slideFormHelper.getNext(
                  field: field,
                  type: widget.type,
                  selectedValues:
                      getFieldsValues(field: field, type: widget.type),
                );

                if (nextField != null &&
                    nextField['type'] == InputFieldType_OAuthResource) {
                  oAuthDropdowns["${nextField['id']}"] = value;
                }

                if (mounted) setState(() {});
              });
            },
          ),
          if (errorText?.isNotEmpty ?? false)
            Text(errorText!, style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget folderSearchField({
    required Map field,
    required SlideTypeFull? type,
  }) {
    Map? _properties = widget.slide?.properties?["${field['id']}"];

    if (folderSearchControllers[field['key']] == null) {
      if (_properties?['propertyValue'] != null) {
        String? value = _properties?['propertyValue'].toString();
        folderSearchControllers[field['key']] =
            TextEditingController(text: value);
      } else if (field['default'] != null && field['default'] is num) {
        folderSearchControllers[field['key']] =
            TextEditingController(text: field['default'].toString());
      } else {
        folderSearchControllers[field['key']] =
            TextEditingController(text: field['default']);
      }
    }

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

          final selectedFolder =
              await Navigator.of(context).push(AppRoutes.integrationFolder(
            slide: widget.type!,
            field: field,
            url: url,
          ));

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

  Widget dynamicDate({required Map field}) {
    Map? _properties = widget.slide?.properties?["${field['id']}"];
    String? formattedDate;
    if (_properties?['propertyValue'] != null) {
      DateTime? date;
      if (_properties?['propertyValue'].runtimeType == int) {
        date =
            DateTime.fromMillisecondsSinceEpoch(_properties?['propertyValue']);
      } else if (_properties?['propertyValue'].runtimeType == String) {
        try {
          date = DateTime.parse(_properties?['propertyValue']);
        } catch (e) {}
      }

      if (date == null) return Container();

      dateItems[field['name']] = date;
      properties["${field['id']}"]?["propertyValue"] =
          _properties?['propertyValue'].toString();
    }
    if (dateItems[field['name']] != null)
      formattedDate = DateHelper.ddmmyyyy.format(dateItems[field['name']]!);

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: TextEditingController(
                text: formattedDate != null ? formattedDate : '',
              ),
              decoration: InputDecoration(
                errorStyle: errorMessageStyle,
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (_) =>
                  validators.dateValidator(date: formattedDate, field: field),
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
                          properties["${field['id']}"]!["propertyValue"] =
                              selectedDate.millisecondsSinceEpoch.toString();
                        });
                      }
                    },
                  );
                },
              )),
        ],
      ),
    );
  }

  Widget dynamicMultiselect({
    required Map field,
    required SlideTypeFull? type,
  }) {
    if (connection == null) return Container();

    List _multiselectItems = slideFormHelper
        .getCachesOAuthResources(field: field, type: type, values: {});

    String fieldValue = '';

    for (var id in selectedMultiselectItems['${field['id']}'] ?? []) {
      if (id != null) {
        Map _selectedItem = _multiselectItems.firstWhere(
          (element) => element['id'].toString() == id.toString(),
          orElse: () => {},
        );
        if (_selectedItem.isNotEmpty) {
          if (fieldValue.isEmpty)
            fieldValue += '${_selectedItem['name']}';
          else
            fieldValue += ', ${_selectedItem['name']}';
        }
      }
    }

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

        if (_multiselectItems.isNotEmpty) {
          selectedMultiselectItems['${field['id']}'] = await showDialog(
            context: context,
            builder: (_) => MultiselectDialogContent(
              items: _multiselectItems,
              selectedItems: selectedMultiselectItems['${field['id']}'] ?? [],
            ),
          );

          String ids = '';
          selectedMultiselectItems['${field['id']}']?.forEach((value) {
            if (value != null) {
              if (ids.isEmpty) {
                ids = '$value';
              } else if (ids.isNotEmpty) {
                ids += ',$value';
              }
            }
          });
          properties["${field['id']}"]?["propertyValue"] = ids;
        }

        Future.delayed(
          Duration(milliseconds: 100),
          () => validateDynamicForms(field),
        );
        if (mounted) setState(() {});
      },
    );
  }

  Widget dynamicTime({required Map field}) {
    Map _properties = widget.slide!.properties!["${field['id']}"];

    String? time;

    if (_properties['propertyValue'] != null &&
        timeItems[field['name']] == null) {
      int hours = Duration(seconds: _properties['propertyValue']).inHours;
      int minutes =
          Duration(seconds: _properties['propertyValue'] - (hours * 3600))
              .inMinutes;

      timeItems[field['name']] = TimeOfDay(hour: hours, minute: minutes);

      properties["${field['id']}"]!["propertyValue"] =
          _properties['propertyValue'].toString();
    }

    TimeOfDay? timeOfDay = timeItems[field['name']];

    if (timeOfDay != null) {
      String dayPeriod = 'PM';
      if (timeOfDay.period == DayPeriod.am) dayPeriod = 'AM';
      time = "${timeOfDay.hour}:${timeOfDay.minute}  $dayPeriod";
    }

    return Padding(
      padding: _styles.chooseAssetPaddingTop,
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: TextEditingController(text: time != null ? time : ''),
              readOnly: true,
              decoration: InputDecoration(errorStyle: errorMessageStyle),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (_) =>
                  validators.timeValidator(time: time, field: field),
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

                        properties["${field['id']}"]!["propertyValue"] =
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
    Map? _properties = widget.slide?.properties?["${field['id']}"];

    if ((fileNameControllers[field['name']]?.text == null ||
            fileNameControllers[field['name']]!.text.isEmpty) &&
        _properties != null &&
        _properties['propertyValue'] != null) {
      properties["${field['id']}"]!["propertyValue"] =
          _properties['propertyValue'];
      fileNameControllers[field['name']]?.text = _properties['propertyValue'];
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
                  controller: fileNameControllers[field['name']],
                  readOnly: true,
                  autovalidateMode: AutovalidateMode.disabled,
                  validator: (_) => validators.assetValidator(
                      field: field,
                      text: fileNameControllers[field['name']]?.text),
                  decoration: InputDecoration(
                    errorStyle: errorMessageStyle,
                    suffixIcon: GestureDetector(
                      child: Icon(Icons.clear),
                      onTap: () {
                        fileNameControllers[field['name']]?.text = '';
                        properties["${field['id']}"]!["propertyValue"] = null;
                        _validateDynamicTextFields();
                      },
                    ),
                  ),
                ),
              ),
              _chooseFileButton(field: field),
            ],
          ),
        ],
      ),
    );
  }

  Widget dynamicCheckbox({required Map field}) {
    Map? _properties = widget.slide?.properties?["${field['id']}"];
    if (checkboxItems[field['name']] == null) {
      checkboxItems[field['name']] = field['default'];
      if (_properties?["propertyValue"] != null &&
          _properties?["propertyValue"] is bool) {
        checkboxItems[field['name']] = _properties?["propertyValue"];
      }
    }
    properties["${field['id']}"]?["propertyValue"] =
        checkboxItems[field['name']].toString();
    return CheckboxListTile(
      tristate: true,
      value: checkboxItems[field['name']],
      activeColor: Theme.of(context).primaryColor,
      isThreeLine: false,
      title: Text(field['description'] ?? ''),
      onChanged: (bool? status) {
        status ??= false;
        checkboxItems[field['name']] = status;
        properties["${field['id']}"]?["propertyValue"] = status.toString();
        if (mounted) setState(() {});
      },
    );
  }

  Widget advancedCheckbox({required Map field}) {
    Map? _properties = widget.slide!.properties!["${field['id']}"];
    if (checkboxItems[field['name']] == null) {
      checkboxItems[field['name']] = field['default'];
      if (_properties?["propertyValue"] != null) {
        checkboxItems[field['name']] = _properties?["propertyValue"];
      }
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
            selectedMultiselectItems['${_field['id']}'] = [];
          }
        }
        break;
      } else {
        if (_field['type'] == InputFieldType_OAuthResource) {
          oAuthDropdowns["${_field['id']}"] = [];
          oauthDropdownItems[_field['name']] = null;
        } else if (_field['type'] == InputFieldType_OAuthResourceMultiselect) {
          selectedMultiselectItems['${_field['id']}'] = [];
        }
      }
    }

    if (mounted) setState(() {});
  }

  Widget dynamicSelectOption({required Map field}) {
    Map? _properties = widget.slide?.properties?["${field['id']}"];

    if (_properties != null &&
        _properties['propertyValue'] != null &&
        dropdownItems[field['name']] == null &&
        _properties['propertyValue'] is int) {
      dropdownItems[field['name']] = _properties['propertyValue'];
      properties["${field['id']}"]?["propertyValue"] =
          _properties['propertyValue'].toString();
    }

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
    if (field['required'] && (errorText?.isNotEmpty ?? false)) {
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
            Text(errorText!, style: errorMessageStyle)
        ],
      ),
    );
  }

  Widget dynamicInputField({required Map field}) {
    Map? _properties = widget.slide?.properties?["${field['id']}"];
    if (inputControllers[field['name']] == null) {
      if (_properties?['propertyValue'] != null) {
        String? value = _properties?['propertyValue'].toString();
        inputControllers[field['name']] = TextEditingController(text: value);
      } else if (field['default'] != null && field['default'] is num) {
        inputControllers[field['name']] =
            TextEditingController(text: field['default'].toString());
      } else {
        inputControllers[field['name']] =
            TextEditingController(text: field['default']);
      }
      inputNodes[field['name']] = FocusNode();
    }

    return Column(
      children: [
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
          controller: inputControllers[field['name']],
          focusNode: inputNodes[field['name']],
          maxLines: field['type'] == InputFieldType_Textarea ? 3 : 1,
          minLines: 1,
          decoration: InputDecoration(
            suffix: field['type'] == InputFieldType_Email
                ? copyIcon(field: field)
                : Container(height: 0, width: 0),
          ),
          autovalidateMode: AutovalidateMode.disabled,
          readOnly: field['disabled'] ?? false,
          keyboardType: field['type'] == InputFieldType_Number
              ? TextInputType.number
              : TextInputType.text,
          onChanged: (_) => validateDynamicForms(field),
          validator: (_) {
            properties["${field['id']}"]!["propertyValue"] =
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
      ],
    );
  }

  Widget _chooseFileButton({required Map field}) => MaterialButton(
        onPressed: () {
          List<String> types = [];

          field['fileTypes'].forEach((type) => types.add(type));

          Navigator.of(context)
              .push(AppRoutes.contentPage(selectable: true, fileTypes: types))
              .then((file) {
            if (file != null && file is AssetFile && mounted) {
              setState(() {
                fileNameControllers[field['name']]!.text = file.assetName!;
                properties["${field['id']}"]!["propertyValue"] = file.assetName;
                validateDynamicForms(field);
              });
            }
          });
        },
        shape: RoundedRectangleBorder(
            borderRadius: _styles.actionButtonBorderRadius),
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

  Widget _updateButton() {
    List<String?> _errors = _validationErrors.values.toList();

    try {
      _errors.remove('');
      _errors.removeWhere((value) => value == null);
    } catch (e) {}

    return Container(
      margin: _styles.createButtonVerticalMargin,
      child: MaterialButton(
        disabledColor: Theme.of(context).colorScheme.secondary,
        onPressed: _errors.isEmpty && _dynamicFormIsValid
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

                bool formIsValid = _dynamicFormIsValid &&
                    _requiredFormIsValid &&
                    !selectOptionItemsValidationStatus.values.contains(false) &&
                    _errors.isEmpty;

                if (!formIsValid) return;
                if (mounted) setState(() => isLoading = true);

                int? durationInSeconds;
                try {
                  durationInSeconds = int.parse(_durationController.text);
                } catch (e) {}

                bool _updated = await AppModel().slide.updateSlide(
                      slideName: _nameController.text,
                      properties: properties,
                      durationInSeconds: durationInSeconds,
                      slideTypeId: widget.type!.id,
                      playlistId: widget.playlistId,
                      slide: widget.slide!,
                      tags: _tags,
                    );
                DefaultCacheManager().removeFile(
                    '${widget.slide!.location}${BoldcastUrls().preview}');
                if (mounted) setState(() => isLoading = false);
                if (_updated) Navigator.of(context).pop();
              }
            : null,
        padding: _styles.createButtonPadding,
        shape: RoundedRectangleBorder(
            borderRadius: _styles.actionButtonBorderRadius),
        color: Theme.of(context).primaryColor,
        child: Text(
          locals.update.toUpperCase(),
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
                        onTap: () {
                          if (mounted) setState(() => _tags.remove(_tag));
                        },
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
          child: Icon(Icons.add),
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
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: _nameController,
      focusNode: _nameFieldFocusNode,
      decoration: InputDecoration(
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
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: _durationController,
      focusNode: _durationFieldFocusNode,
      decoration: InputDecoration(
        labelText: locals.timeInSeconds,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      onChanged: (_) {
        if (mounted) setState(() {});
      },
      keyboardType: TextInputType.number,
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
            locals.slideProperties,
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
                  imageUrl: '${BoldcastUrls().baseUrl}${widget.type!.icon}',
                  httpHeaders: {'Authorization': ApiHeaders.authorization},
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    children: <Widget>[
                      Text(
                        widget.type!.name!,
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
              ),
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
        ?.copyWith(color: Theme.of(context).primaryColorDark) ?? TextStyle(
        color: Theme.of(context).primaryColorDark);
    super.didChangeDependencies();
  }

  Future makeInitialRequestAndFillFields({
    required Map field,
    required SlideTypeFull? type,
    Map<int, String>? values = const {},
  }) async {
    List<OAuthResource> value = await slideFormHelper.makeFieldRequest(
        field: field,
        type: widget.type,
        values: getFieldsValues(field: field, type: widget.type));

    var nextField = slideFormHelper.getNext(
      field: field,
      type: widget.type,
      selectedValues: requestValues,
    );

    if (nextField != null &&
        nextField['type'] == InputFieldType_OAuthResource) {
      oAuthDropdowns["${nextField['id']}"] = value;
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tagController.dispose();
    _durationController.dispose();
    inputControllers.forEach((_key, _value) => _value.dispose());
    fileNameControllers.forEach((_key, _value) => _value.dispose());
    connectionsStreamSubscription.cancel();
    workspaceIntegrationSubscription.cancel();
    super.dispose();
  }

  // Function for initialize variables and set initial values.
  void init() {
    // Initialize name and Duration fields.
    _nameController.text = widget.slide!.slideName ?? '';
    _durationController.text = '${widget.slide?.durationInSeconds ?? 60}';

    // INitialize tags.
    widget.slide?.tags?.forEach((tag) => _tags.add(tag.toString()));

    List<bool> _requiredFields = [];

    widget.type?.inputFields?.forEach((field) {
      properties["${field['id']}"] = {};
      properties["${field['id']}"]?["propertyValue"] = null;

      Map? _properties = widget.slide?.properties?["${field['id']}"];

      if (_properties is Map) {
        for (var _key in _properties.keys.toList()) {
          int index = _properties.keys.toList().indexOf(_key);
          properties["${field['id']}"]?['$_key'] =
              _properties.values.toList()[index].toString();
        }
      }

      if (field['type'] == InputFieldType_OAuthResourceSearch) {
        var next = ToNextField().getNext(field: field, type: widget.type);
        if (next != null) {
          if (field['for'] == next['key']) {
            Map? props = widget.slide?.properties?["${next['id']}"];
            List<String> path = (props!['propertyValue'] as String).split('/');
            path.removeLast();
            String folderPath = Uri.encodeComponent(
              path.join('/'),
            );

            properties["${field['id']}"]?["propertyValue"] = folderPath;
          }
        }
      }

      // need to populate oauth dropdown items too
      if (field["type"] == InputFieldType_OAuth ||
          field["type"] == InputFieldType_OAuthResource) {
        oauthDropdownItems["${field['id']}"] = widget
            .slide?.properties?["${field['id']}"]?["propertyValue"]
            .toString();
        if (field["type"] == InputFieldType_OAuth) {
          oAuthConnectionId = widget
              .slide?.properties?["${field['id']}"]?["propertyValue"]
              .toString();
        }
      }

      if (field['type'] == InputFieldType_ClientToken) {
        oauthDropdownItems["${field['key']}"] = widget
            .slide?.properties?["${field['id']}"]?["propertyValue"]
            .toString();
      }

      // Polulate Multiselect resources.
      else if (field["type"] == InputFieldType_OAuthResourceMultiselect) {
        var _item = properties["${field['id']}"]?["propertyValue"];
        if (_item is String) {
          selectedMultiselectItems['${field['id']}'] = _item.split(',');
        } else if (_item is List) {
          selectedMultiselectItems['${field['id']}'] = _item;
        }
        oauthDropdownItems["${field['id']}"] = widget
            .slide?.properties?["${field['id']}"]?["propertyValue"]
            .toString();
      } else if (field["type"] == InputFieldType_Checkbox) {
        checkboxItems[field['name']] = false;
        if (properties["${field['id']}"]?["propertyValue"] == 'true')
          checkboxItems[field['name']] = true;
      }

      if ((field['required'] ?? true) &&
          (properties["${field['id']}"]?['propertyValue'] ?? '')
              .toString()
              .isEmpty) {
        _requiredFields.add(field['required']);
      }

      makeInitialRequestAndFillFields(field: field, type: widget.type);
    });

    _dynamicFormIsValid = !_requiredFields.contains(true);

    widget.type?.advancedInput?.forEach((field) {
      properties["${field['id']}"] = {};
      properties["${field['id']}"]?["propertyValue"] = null;
      if (field["type"] == "checkbox") {
        checkboxItems[field['name']] = field['default'];
        checkboxItems[field['name']] ??= false;
      }
    });

    // Listen connection changes.
    connectionsStreamSubscription =
        AppModel().workspaces.connections.listen((_connection) {
      if (mounted) setState(() => connection = _connection);
    });

    workspaceIntegrationSubscription =
        AppModel().integrations.integrationsStream.listen((_integrations) {
      if (mounted) setState(() => integrations = _integrations);
    });

    WidgetsBinding.instance!.addPostFrameCallback((timeStamp) {
      if (mounted) setState(() {});
    });
  }

  Map<String, String> getFieldsValues({
    required Map field,
    required SlideTypeFull? type,
  }) {
    String? _selectedValue = properties["${field['id']}"]?['propertyValue'];
    requestValues['${field['key']}'] = _selectedValue ?? '';
    return requestValues;
  }

  void _validateDynamicTextFields() {
    _dynamicFormIsValid = _dynamicFormKey.currentState?.validate() ?? false;
    if (mounted) setState(() {});
  }

  void validateDynamicForms(Map? type) {
    List _types = [];

    if (type != null)
      _types = [type];
    else
      _types = widget.type?.inputFields ?? [];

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
          // setState(() {
          // _validationErrors["${field['id']}"] =
          //     validators.oauthSelectOptionValidator(
          //   text: oauthDropdownItems['${field['id']}'],
          //   field: field,
          // );
          // });
          _validateDynamicTextFields();

          break;
        case InputFieldType_OAuthResource:
          _validateDynamicTextFields();
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            text: oauthDropdownItems["${field['id']}"],
            field: field,
          );
          break;
        case InputFieldType_Email:
          _validateDynamicTextFields();
          break;
        case InputFieldType_OAuth:
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            field: field,
            text: oauthDropdownItems["${field['id']}"],
          );
          break;
        case InputFieldType_ClientToken:
          _validationErrors["${field['id']}"] =
              validators.oauthSelectOptionValidator(
            field: field,
            text: oauthDropdownItems[field['key']],
          );
          break;
        case InputFieldType_OAuthResourceSearch:
          _validateDynamicTextFields();
          _validationErrors["${field['id']}"] = validators.oauthSearchValidator(
            field: field,
            text: folderSearchControllers[field['key']]?.text ?? '',
          );
          break;
      }
    }
    setState(() {});
  }
}

class MultiselectDialogContent extends StatefulWidget {
  final List items;
  final List? selectedItems;

  MultiselectDialogContent({
    required this.items,
    this.selectedItems,
  });

  @override
  _MultiselectDialogContentState createState() =>
      _MultiselectDialogContentState();
}

class _MultiselectDialogContentState extends State<MultiselectDialogContent> {
  List selectedItems = [];

  @override
  void initState() {
    selectedItems = List.from(widget.selectedItems ?? []);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: widget.items.map((item) {
            return CheckboxListTile(
              value: selectedItems.indexOf(item["id"]) > -1,
              title: Text(item['name']),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() {
                    if (selectedItems.indexOf(item["id"]) == -1)
                      selectedItems.add(item["id"]);
                  });
                } else if (!status && mounted) {
                  setState(() {
                    if (selectedItems.indexOf(item["id"]) > -1)
                      selectedItems.remove(item["id"]);
                  });
                }
              },
            );
          }).toList(),
        ),
        Padding(
          padding: SlideFormStyles().multiselectDialogPaddingVertical,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.cancel),
                onPressed: () => Navigator.of(context).pop(null),
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () => Navigator.of(context).pop(selectedItems),
              ),
            ],
          ),
        )
      ],
    );
  }
}
