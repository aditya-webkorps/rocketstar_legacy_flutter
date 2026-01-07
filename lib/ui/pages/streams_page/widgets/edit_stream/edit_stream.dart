import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/edit_stream_styles.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/default_fields.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/recipients.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/settings.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/schedule/schedule_stream.dart';
import 'package:boldcast_v3/ui/widgets/stepper/stepper.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';

class EditStream extends StatefulWidget {
  final Function(bool) isLoading;
  final bool needsDuplicate;

  EditStream({
    required this.isLoading,
    this.needsDuplicate = false,
  });

  @override
  _EditStreamState createState() => _EditStreamState();
}

class _EditStreamState extends State<EditStream> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Current step index.
  int currentStep = 0;

  // Selected properties.
  Map properties = {};

  // Styles object.
  final EditStreamStyles _styles = EditStreamStyles();

  // Form key.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
            _scheduleDate(),
            _stepper(),
          ],
        ),
      ),
    );
  }

  Widget _scheduleDate() {
    DateTime? _date =
        AppModel().notifications.selectedNotification?.publishTimestamp;

    if (_date == null) return Container();
    String _dateInStrng = DateHelper.yMMMMd.format(_date);
    return Container(
      alignment: Alignment.centerLeft,
      child: Text(
        '${AppLocalizations().scheduledFor} $_dateInStrng',
        textAlign: TextAlign.start,
        style: Theme.of(context).primaryTextTheme.titleSmall?.copyWith(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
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
                showScheduleDialog: showScheduleDialog,
                showDeliverNowDialog: showDeliverNowDialog,
                previousStep: previousStep,
                nextStep: nextStep,
                duplicate: widget.needsDuplicate),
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
    // Get selected notification object.
    Map _data = AppModel().notifications.selectedNotification!.getMapForAPI();

    // Add properties.
    _data['properties'] = properties;
    _data["workspaceId"] = AppModel().workspaces.selectedWorkspace?.id;

    // Show loading.
    widget.isLoading(true);

    // Close dialog.
    Navigator.of(context).pop();

    if (!deliverNow) Navigator.of(context).pop();

    // If needs duplicate seleted Stream, copy properties
    // and add new stream.
    if (widget.needsDuplicate) {
      // Add notification.
      await AppModel().notifications.addNotification(properties: _data);
    }
    // Update existing stream.
    else if (!widget.needsDuplicate) {
      // Edit notification.
      await AppModel().notifications.editNotification(properties: _data);
    }

    // Hide loading.
    widget.isLoading(false);
  }

  void nextStep() {
    if (mounted) setState(() => currentStep++);
  }

  void previousStep() {
    if (mounted) setState(() => currentStep--);
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.streamProperties,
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
