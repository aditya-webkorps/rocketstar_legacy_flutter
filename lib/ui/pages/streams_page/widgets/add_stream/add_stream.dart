import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/default_fields.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/recipients.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/settings.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/edit_stream_styles.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/schedule/schedule_stream.dart';

import 'package:boldcast_v3/ui/widgets/stepper/stepper.dart';
import 'package:flutter/material.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';

class AddStream extends StatefulWidget {
  final Function(bool) isLoading;

  AddStream({required this.isLoading});

  @override
  _AddStreamState createState() => _AddStreamState();
}

class _AddStreamState extends State<AddStream> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Current step index.
  int currentStep = 0;

  // Selected properties.
  Map properties = {};

  // Form key.
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  // Styles object.
  final EditStreamStyles _styles = EditStreamStyles();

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
            _stepper(),
          ],
        ),
      ),
    );
  }

  Widget _stepper() {
    return Container(
      height: MediaQuery.of(context).size.height * _styles.stepperHeightFactor,
      child: CustomStepper(
        type: StepperType.vertical,
        controlsBuilder: (
          BuildContext context, {
          VoidCallback? onStepContinue,
          VoidCallback? onStepCancel,
        }) =>
            Container(),
        currentStep: currentStep,
        steps: [
          Step(
            title: Text(locals.defaultFields),
            content: DefaultFields(nextStep: nextStep),
            isActive: currentStep == 0,
          ),
          Step(
            title: Text(locals.settings),
            content: Settings(
              nextStep: nextStep,
              previousStep: previousStep,
              onPropertiesChange: (_) {
                properties = _ ?? {};
              },
            ),
            isActive: currentStep == 1,
          ),
          Step(
            title: Text(locals.recipients),
            content: Recipients(
              saveAndSchedule: showScheduleDialog,
              showDeliverNowDialog: showDeliverNowDialog,
              previousStep: previousStep,
              nextStep: nextStep,
            ),
            isActive: currentStep == 2,
          ),
        ],
      ),
    );
  }

  void showScheduleDialog() {
    Dialogs().showMainDialog(
      content: ScheduleStream(saveAndSchedule: saveAndSchedule),
    );
  }

  void showDeliverNowDialog() async {
    bool confirmed = await Dialogs().showConformationDialog(
      title: AppLocalizations().deliverImmediately,
      description:
          AppLocalizations().thisStreamWillBeDeliveredToRecipientsImmediately,
      denyButtonName: AppLocalizations().no,
      acceptButtonName: AppLocalizations().yes,
    );

    if (confirmed) {
      AppModel().notifications.selectedNotification!.schedules = [];
      AppModel().notifications.selectedNotification!.publishTimestamp = null;
      await saveAndSchedule(deliverNow: true);
    }
  }

  Future<void> saveAndSchedule({
    bool deliverNow = false,
  }) async {
    Map _data = AppModel().notifications.selectedNotification!.getMapForAPI();

    // Add properties.
    _data['properties'] = properties;
    _data["workspaceId"] = AppModel().workspaces.selectedWorkspace?.id;

    // Show loading.
    widget.isLoading(true);

    // Close dialog.
    Navigator.of(context).pop();

    if (!deliverNow) Navigator.of(context).pop();

    // Add notification.
    await AppModel().notifications.addNotification(properties: _data);

    // Hide loading.
    widget.isLoading(false);
  }

  void nextStep() {
    if (mounted) {
      setState(() {
        currentStep++;
      });
    }
  }

  void previousStep() {
    if (mounted) {
      setState(() {
        currentStep--;
      });
    }
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.newStream,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.recipient,
            size: _styles.tileIconWidth,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    AppModel().notifications.setSelectedNotification(null);
    super.dispose();
  }
}
