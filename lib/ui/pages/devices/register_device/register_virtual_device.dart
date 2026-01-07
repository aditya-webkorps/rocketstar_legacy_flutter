import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/multiselect_widgets/multiselect_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';
import 'package:majascan/majascan.dart' as scanner;

import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_device_styles.dart';

class RegisterVirtualDevice extends StatefulWidget {
  @override
  _RegisterVirtualDeviceState createState() => _RegisterVirtualDeviceState();
}

class _RegisterVirtualDeviceState extends State<RegisterVirtualDevice> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  List<DropdownMenuItem<int>>? groupDropdownMenu = [];
  int? selectedGroupDropdown;
  List<DropdownMenuItem<int>>? playlistDropdownMenu = [];
  int? selectedPlaylistDropdown;
  final TextEditingController? nameController = TextEditingController();
  final TextEditingController? registrationCodeController =
      TextEditingController();
  File? selectedFile;
  bool isLoading = false;
  List<Schedule?>? _selectedSchedules = [];
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final RegisterDeviceStyles _styles = RegisterDeviceStyles();

  // Stream subscription objects.
  StreamSubscription? devicesGroupsStreamSubscription;
  StreamSubscription? devicesStreamSubscription;

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              title(),
              _styles.divider,
              pickImage(),
              Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    name(),
                    registrationCode(),
                    groupDropdown(),
                    playlistDropdown(),
                    schedulesDropdown(),
                  ],
                ),
              ),
              claimButton(),
            ],
          ),
        ),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
      ],
    );
  }

  Widget title() {
    return Padding(
      padding: _styles.headerPaddingHorizontal,
      child: Text(
        locals.registerVirtualPlayer,
        style: Theme.of(context).primaryTextTheme.headlineLarge
      ),
    );
  }

  Widget registrationCode() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: _styles.registrationCodeFlexFactor,
          child: Container(
            margin: _styles.textFieldsMargin,
            child: TextFormField(
              validator: (_) => registrationCodeController!.text.isEmpty
                  ? locals.registrationCodeCantBeEmpty
                  : null,
              controller: registrationCodeController,
              decoration: InputDecoration(
                  labelText: locals.registrationCode,
                  labelStyle: Theme.of(context).primaryTextTheme.bodySmall),
            ),
          ),
        ),
        Spacer(flex: _styles.registrationCodeSpacerFlexFactor),
        Flexible(
          flex: _styles.registrationCodeQRFlexFactor,
          child: Center(
            child: Container(
              margin: _styles.qrScannerMarginVertical,
              height: DynamicSize.size(
                  size: _styles.qrScannerImagesize,
                  screenWidth: MediaQuery.of(context).size.width),
              width: _styles.qrScannerImagesize,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  String? photoScanResult = await scanner.MajaScan.startScan();
                  if (mounted && photoScanResult != null)
                    setState(() {
                      registrationCodeController!.text = photoScanResult;
                    });
                },
                child: Image.asset(AppImages.qr),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget pickImage() {
    double width = MediaQuery.of(context).size.width * _styles.widthFactor;

    if (AppModel().ui.deviceIsIpad) {
      width =
          MediaQuery.of(context).size.width * _styles.imageWidthFactorInIpad;
      if (MediaQuery.of(context).orientation == Orientation.landscape) {
        width = MediaQuery.of(context).size.width *
            _styles.imageWidthFactorInLandscapeIpad;
      }
    }
    Image _image = Image.asset(
      AppImages.boldcastLargeLogo,
      fit: BoxFit.fitWidth,
      width: width,
    );
    if (selectedFile != null) {
      _image = Image.file(
        selectedFile!,
        fit: BoxFit.fitWidth,
        width: width,
      );
    }

    return Container(
      width: width,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          _image,
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: width,
              height: DynamicSize.size(
                  size: _styles.addImageButtonHeight,
                  screenWidth: MediaQuery.of(context).size.width),
              child: TextButton(
                child: Container(
                  child: Text(
                    AppLocalizations.of(context)!.addImage.toUpperCase(),
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_BOLD,
                        color: Theme.of(context).scaffoldBackgroundColor),
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context)
                      .colorScheme.secondary
                      .withOpacity(AppThemes.OPACITY_MIDDLE),
                ),
                onPressed: () async {
                  // Pick image source
                  ImageSource? imageSource =
                      await Dialogs().selectImageSource();

                  // Pick image.
                  if (imageSource != null) {
                    XFile? _file =
                        await ImagePicker().pickImage(source: imageSource);

                    if (_file != null && mounted) {
                      setState(() {
                        selectedFile = File(_file.path);
                      });
                    }
                  }
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget name() {
    return Container(
      margin: _styles.textFieldsMargin,
      child: TextFormField(
        validator: (_) =>
            nameController!.text.isEmpty ? locals.playerNameCantBeEmpty : null,
        controller: nameController,
        decoration: InputDecoration(
          labelText: locals.name,
          labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
        ),
      ),
    );
  }

  Widget groupDropdown() {
    return Container(
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(locals.group, style: Theme.of(context).primaryTextTheme.bodySmall),
          DropdownButton(
            value: selectedGroupDropdown,
            items: groupDropdownMenu,
            disabledHint: Container(),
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
              if (mounted)
                setState(() {
                  selectedGroupDropdown = _data;
                });
            },
          ),
        ],
      ),
    );
  }

  Widget playlistDropdown() {
    return Container(
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.channel,
            style: Theme.of(context).primaryTextTheme.bodySmall,
          ),
          DropdownButton(
            value: selectedPlaylistDropdown,
            items: playlistDropdownMenu,
            disabledHint: Container(),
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
              if (mounted)
                setState(() {
                  selectedPlaylistDropdown = _data;
                });
            },
          ),
        ],
      ),
    );
  }

  Widget schedulesDropdown() {
    String fieldValue = '';

    _selectedSchedules!.forEach((value) {
      if (value == null) return;
      if (value.scheduleName != null) {
        if (fieldValue.isEmpty) {
          fieldValue += value.scheduleName!;
        } else {
          fieldValue += ', ${value.scheduleName}';
        }
      }
    });

    return InkWell(
      child: AbsorbPointer(
        child: TextFormField(
          readOnly: true,
          autovalidateMode: AutovalidateMode.always,
          controller: TextEditingController(text: fieldValue),
          validator: (_) {
            return null;
          },
          decoration: InputDecoration(
            labelText: locals.schedules,
            labelStyle: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
        ),
      ),
      onTap: () async {
        await showDialog(
          context: context,
          builder: (_) => SchedulesMultiselectDialog(
            onSave: (_) {
              if (mounted) {
                setState(() {
                  _selectedSchedules = _;
                });
              }
            },
            scehdules: _selectedSchedules,
          ),
        );

        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Widget claimButton() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.claim.toUpperCase(),
      onTap: () async {
        bool validationState = _formKey.currentState!.validate();
        if (validationState && mounted) {
          setState(() {
            isLoading = true;
          });
          UsersResponse<Map> response = await (AppModel().devices.createDevice(
                deviceName: nameController!.text,
                deviceGroupId: selectedGroupDropdown,
                playlistId: selectedPlaylistDropdown,
                image: selectedFile,
                code: registrationCodeController!.text,
                typeId: 2,
                schedules:
                    _selectedSchedules!.map((_) => {'id': _?.id}).toList(),
              ) as FutureOr<UsersResponse<Map<dynamic, dynamic>>>);
          setState(() {
            isLoading = false;
          });
          if (response.response != null) Navigator.pop(context);
        }
      },
    );
  }

  initListeners() {
    devicesGroupsStreamSubscription =
        AppModel().devicesGroups.devicesGroupsStream.listen((_devicGroups) {
      if (mounted) {
        setState(() {
          groupDropdownMenu = AppModel()
              .ui
              .generatedeviceGroupDropdownItems(deviceGroup: _devicGroups);
        });
      }
    });

    devicesStreamSubscription = AppModel().devices.devicesStream.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void init() {
    playlistDropdownMenu = AppModel().ui.generatePlaylistDropdownItems(
        playlist:
            AppModel().playlist.playlistsStream.value ?? []);
    initListeners();
  }

  @override
  void dispose() {
    devicesStreamSubscription?.cancel();
    devicesGroupsStreamSubscription?.cancel();
    super.dispose();
  }
}
