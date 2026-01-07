import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:boldcast_v3/ui/widgets/tags_view/tags_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_individual_device/edit_individual_device_styles.dart';

class EditIndividualDeviceDialog extends StatefulWidget {
  final Device? device;
  final Function(String) nameChanged;
  final Function(bool)? isLoading;

  EditIndividualDeviceDialog({
    required this.device,
    required this.nameChanged,
    this.isLoading,
  });

  @override
  _EditIndividualDeviceDialogState createState() =>
      _EditIndividualDeviceDialogState();
}

class _EditIndividualDeviceDialogState
    extends State<EditIndividualDeviceDialog> {
  // Loacalization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading status.
  bool isLoading = false;

  // Device orientation.
  late int orientationMode;

  // Device notificatio status.
  bool? notificationsEnabled;

  // Selected file.
  File? selectedFile;

  // Text field controllers.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController timeZoneController = TextEditingController();
  final TextEditingController sourcesController = TextEditingController();

  // Timezones list.
  List<String> timezones = [];

  // List of sources.
  List? sources = [];

  StreamSubscription? deviceStreamSubscription;
  final EditIndividualDeviceStyles _styles = EditIndividualDeviceStyles();

  @override
  void initState() {
    super.initState();

    sources = widget.device?.sources ?? [];

    // Listen Device changes.
    deviceStreamSubscription = AppModel().devices.devicesStream.listen((_) {
      if (mounted) setState(() {});
    });

    // INitial values.
    notificationsEnabled = widget.device?.notificationsEnabled ?? false;
    orientationMode = widget.device?.deviceOrientation?.id ?? 0;
    nameController.text = widget.device?.deviceName ?? '';
    timeZoneController.text = widget.device?.timezoneKey ?? '';
    readTimeZonesFromJson();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: _styles.headerPaddingHorizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      locals.editPlayer,
                      style: Theme.of(context).primaryTextTheme.headlineLarge
                    ),
                    Image.asset(
                      AppImages.tv,
                      width: _styles.uploadIconSize,
                      height: _styles.uploadIconSize,
                      color: Theme.of(context).primaryColorDark,
                    )
                  ],
                ),
              ),
              _styles.divider,
              pickImage(),
              orientation(),
              nameTextField(),
              timeZoneTextField(),
              sourcesWidget(),
              notifications(),
              saveButton(),
            ],
          ),
        ),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
      ],
    );
  }

  Widget orientation() {
    return Container(
      margin: _styles.orientationVerticalMargin,
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: <Widget>[
          AnimatedContainer(
            duration: _styles.animationDuration,
            curve: Curves.ease,
            margin: _styles.orientationVerticalMargin,
            child: Text(
              locals.orientation,
              style: Theme.of(context).primaryTextTheme.bodySmall,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              _horizontalOrientation(),
              _verticalRightOrientation(),
              _verticalLeftOrientation(),
            ],
          )
        ],
      ),
    );
  }

  Widget nameTextField() {
    return Container(
      margin: _styles.textFieldsMarginHorizontal,
      child: TextFormField(
        validator: (_) =>
            nameController.text.isEmpty ? locals.playerNameCantBeEmpty : null,
        controller: nameController,
        decoration: InputDecoration(
          labelText: locals.name,
          labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
        ),
      ),
    );
  }

  Widget timeZoneTextField({int? index}) {
    return Container(
      margin: _styles.textFieldsMarginHorizontal,
      child: TypeAheadField<String>(
        controller: timeZoneController,
        builder: (context, controller, focusNode) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: locals.timeZone,
              labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
            ),
          );
        },
        itemBuilder: (BuildContext context, suggestion) =>
            ListTile(title: Text(suggestion)),
        onSelected: (suggestion) =>
            timeZoneController.text = suggestion,
        emptyBuilder: (BuildContext context) => Container(),
        suggestionsCallback: (query) async => timezones
            .where((t) => t.toLowerCase().contains(query.toLowerCase()))
            .toList(),
      ),
    );
  }

  Widget notifications() {
    return Container(
      margin: _styles.notifiacationMargin,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.notifications,
            style: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                  color: Theme.of(context).primaryTextTheme.headlineLarge?.color,
                ),
          ),
          GestureDetector(
            onTap: () {
              notificationsEnabled = !notificationsEnabled!;
              if (mounted) setState(() {});
            },
            child: Switch(
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool value) {
                notificationsEnabled = !notificationsEnabled!;
                if (mounted) setState(() {});
              },
              value: notificationsEnabled!,
            ),
          )
        ],
      ),
    );
  }

  Widget saveButton() {
    return Container(
      width: MediaQuery.of(context).size.width * _styles.saveButtonWidthFactor,
      margin: _styles.saveButtonMarginTop,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: _styles.saveButtonBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Theme.of(context).disabledColor,
        ),
        child: Padding(
          padding: _styles.saveButtonverticalPadding,
          child: Text(
            locals.save.toUpperCase(),
            style: Theme.of(context)
                .primaryTextTheme
                .labelLarge
                ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
          ),
        ),
        onPressed: () async {
          isLoading = true;
          if (mounted) setState(() {});
          List<Future> futures = [];
          if (selectedFile != null) {
            futures.add(
              AppModel().devices.changeDeviceImage(
                  deviceId: widget.device!.id, image: selectedFile),
            );
          }

          futures.add(
            AppModel().devices.updateDevice(
                deviceId: widget.device!.id,
                notificationsEnabled: notificationsEnabled,
                deviceOrientation: orientationMode,
                timezoneKey: timeZoneController.text,
                deviceName: nameController.text,
                sources: sources),
          );
          await Future.wait(futures);

          widget.nameChanged(nameController.text);
          isLoading = false;
          if (mounted) setState(() {});
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Widget _verticalLeftOrientation() {
    return AnimatedContainer(
      duration: Duration(microseconds: 600),
      curve: Curves.fastOutSlowIn,
      width: DynamicSize.size(
          size: _styles.orientationIconSize,
          screenWidth: MediaQuery.of(context).size.width),
      height: _styles.orientationIconSize,
      decoration: orientationMode == 3
          ? BoxDecoration(
              border: Border.all(
                  color: Theme.of(context).primaryTextTheme.headlineLarge?.color ?? Colors.black),
              borderRadius: _styles.orientationIconBorderRadius,
            )
          : BoxDecoration(),
      child: TextButton(
        autofocus: true,
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.orientationIconBorderRadius),
        ),
        child: Image.asset(AppImages.verticalBottomLeft),
        onPressed: () {
          orientationMode = 3;
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _verticalRightOrientation() {
    return AnimatedContainer(
      duration: Duration(microseconds: 600),
      curve: Curves.fastOutSlowIn,
      width: DynamicSize.size(
          size: _styles.orientationIconSize,
          screenWidth: MediaQuery.of(context).size.width),
      height: _styles.orientationIconSize,
      decoration: orientationMode == 2
          ? BoxDecoration(
              border: Border.all(
                  color: Theme.of(context).primaryTextTheme.headlineLarge?.color ?? Colors.black),
              borderRadius: _styles.orientationIconBorderRadius,
            )
          : BoxDecoration(),
      child: TextButton(
        autofocus: true,
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.orientationIconBorderRadius),
        ),
        child: Image.asset(AppImages.verticalBottomRight),
        onPressed: () {
          orientationMode = 2;
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _horizontalOrientation() {
    return AnimatedContainer(
      duration: Duration(microseconds: 600),
      curve: Curves.fastOutSlowIn,
      width: DynamicSize.size(
          size: _styles.horizontalOrientationIconSize,
          screenWidth: MediaQuery.of(context).size.width),
      height: _styles.orientationIconSize,
      decoration: orientationMode == 1
          ? BoxDecoration(
              border: Border.all(
                  color: Theme.of(context).primaryTextTheme.headlineLarge?.color ?? Colors.black),
              borderRadius: _styles.orientationIconBorderRadius)
          : BoxDecoration(),
      child: TextButton(
        autofocus: true,
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.orientationIconBorderRadius),
        ),
        child: Image.asset(AppImages.horizontal),
        onPressed: () {
          orientationMode = 1;
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget sourcesWidget() {
    if (widget.device?.deviceType?.id == 3)
      return TagsViewWidget(
        tags: sources,
        label: locals.ancestorDomains,
        onChange: (List? _tags) => sources = _tags,
        tagsController: sourcesController,
      );

    return Container();
  }

  Widget pickImage() {
    Widget image = Image.network(
      '${widget.device!.location}${BoldcastUrls().deviceImage}?time=${widget.device?.modifiedTimestamp}',
      fit: BoxFit.cover,
      key: ValueKey(
          '${widget.device!.location}${BoldcastUrls().deviceImage}?time=${widget.device?.modifiedTimestamp}'),
      headers: {'Authorization': ApiHeaders.authorization},
    );

    if (selectedFile != null) {
      image = Image.file(selectedFile!, fit: BoxFit.cover);
    }
    return Container(
      width: MediaQuery.of(context).size.width * _styles.widthFactor,
      height: DynamicSize.size(
          size: _styles.addImageHeightsize,
          screenWidth: MediaQuery.of(context).size.width),
      child: Stack(
        children: <Widget>[
          Container(
            width: MediaQuery.of(context).size.width * _styles.widthFactor,
            height: DynamicSize.size(
                size: _styles.addImageHeightsize,
                screenWidth: MediaQuery.of(context).size.width),
            child: image,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: MediaQuery.of(context).size.width * _styles.widthFactor,
              height: DynamicSize.size(
                  size: _styles.addImageButtonHeight,
                  screenWidth: MediaQuery.of(context).size.width),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context)
                      .colorScheme.secondary
                      .withOpacity(AppThemes.OPACITY_MIDDLE),
                ),
                child: Container(
                  child: Text(
                    AppLocalizations.of(context)!.addImage.toUpperCase(),
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_BOLD,
                        color: Theme.of(context).scaffoldBackgroundColor),
                  ),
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

  Future<void> readTimeZonesFromJson() async {
    final String _timeZonesJson =
        await rootBundle.loadString('assets/jsons/timezones.json');
    final Map<String, dynamic> parsedJson = json.decode(_timeZonesJson);
    final List<String> _timeZones = (parsedJson['timezones'] as List)
        .map((t) => t['Europe/Andorra'].toString())
        .toList();

    if (mounted) {
      setState(() {
        timezones = _timeZones;
        timezones.insert(
            0,
            AppLocalizations.of(
                    AppKeys.navigatorKey.currentState!.overlay!.context)!
                .determineAutomatically);
      });
    }
  }

  @override
  void dispose() {
    deviceStreamSubscription?.cancel();
    super.dispose();
  }
}
