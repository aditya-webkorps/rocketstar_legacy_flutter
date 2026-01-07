import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/multiselect_widgets/multiselect_widgets.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/tags_view/tags_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_device_styles.dart';

class WebPlayer extends StatefulWidget {
  @override
  _WebPlayerState createState() => _WebPlayerState();
}

class _WebPlayerState extends State<WebPlayer> {
  // late StreamSubscription _devicesStreamSubscription;
  late StreamSubscription _deviceGroupsStreamSubscription;
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  List<DropdownMenuItem<int>>? groupDropdownMenu = [];
  int? selectedGroupDropdown;
  List<DropdownMenuItem<int>> playlistDropdownMenu = [];
  int? selectedPlaylistDropdown;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController sourcesController = TextEditingController();
  File? selectedFile;
  bool isLoading = false;
  List<Schedule?> _selectedSchedules = [];
  List? sources = [];
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final RegisterDeviceStyles _styles = RegisterDeviceStyles();

  @override
  void initState() {
    playlistDropdownMenu = AppModel().ui.generatePlaylistDropdownItems(
        playlist:
            AppModel().playlist.playlistsStream.value ?? []);

    _deviceGroupsStreamSubscription =
        AppModel().devicesGroups.devicesGroupsStream.listen((_devicGroups) {
      if (mounted) {
        setState(() {
          groupDropdownMenu = AppModel()
              .ui
              .generatedeviceGroupDropdownItems(deviceGroup: _devicGroups);
        });
      }
    });

    // _devicesStreamSubscription = AppModel().devices.devicesStream.listen((_) {
    //   if (mounted) {
    //     setState(() {});
    //   }
    // });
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
                    sourcesWidget(),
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

  Widget schedulesDropdown() {
    String fieldValue = '';

    _selectedSchedules.forEach((value) {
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
          validator: (_) => null,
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
              _selectedSchedules = _ ?? [];
              if (mounted) setState(() {});
            },
            scehdules: _selectedSchedules,
          ),
        );

        if (mounted) setState(() {});
      },
    );
  }

  Widget title() {
    return Padding(
      padding: _styles.headerPaddingHorizontal,
      child: Text(
        locals.createWebPlayer,
        style: Theme.of(context).primaryTextTheme.headlineLarge
      ),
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
                child: Text(
                  AppLocalizations.of(context)!.addImage.toUpperCase(),
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_BOLD,
                      color: Theme.of(context).scaffoldBackgroundColor),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context)
                      .colorScheme.secondary
                      .withOpacity(AppThemes.OPACITY_MIDDLE),
                ),
                onPressed: () async {
                  // Pick image source
                  final ImageSource? imageSource =
                      await Dialogs().selectImageSource();

                  // Pick image.
                  if (imageSource != null) {
                    final XFile? _file =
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
            nameController.text.isEmpty ? locals.playerNameCantBeEmpty : null,
        controller: nameController,
        decoration: InputDecoration(
          labelText: locals.playerName,
          labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
        ),
      ),
    );
  }

  Widget sourcesWidget() {
    return TagsViewWidget(
      tags: sources,
      label: locals.ancestorDomains,
      onChange: (List? _tags) => sources = _tags,
      tagsController: sourcesController,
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
              selectedGroupDropdown = _data;
              if (mounted) setState(() {});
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
              selectedPlaylistDropdown = _data;
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Widget claimButton() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.claim.toUpperCase(),
      onTap: () async {
        bool validationState = _formKey.currentState!.validate();
        if (validationState && mounted) {
          setState(() => isLoading = true);
          final UsersResponse<Map>? response =
              await AppModel().devices.createDevice(
                    deviceName: nameController.text,
                    code: null,
                    deviceGroupId: selectedGroupDropdown,
                    playlistId: selectedPlaylistDropdown,
                    image: selectedFile,
                    typeId: 3,
                    sources: sources,
                    schedules:
                        _selectedSchedules.map((_) => {'id': _?.id}).toList(),
                  );
          setState(() => isLoading = false);
          if (response?.response != null) Navigator.pop(context);
        }
      },
    );
  }

  @override
  void dispose() {
    _deviceGroupsStreamSubscription.cancel();
    // _devicesStreamSubscription.cancel();
    super.dispose();
  }
}
