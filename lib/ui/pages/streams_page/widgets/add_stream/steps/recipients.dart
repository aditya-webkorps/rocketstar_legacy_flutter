import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/edit_stream/steps/multiselect_widgets/multiselect_widgets.dart';
import 'package:boldcast_v3/ui/widgets/buttons/button_with_border.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:flutter/material.dart';

class Recipients extends StatefulWidget {
  final Function()? saveAndSchedule;
  final Function()? showDeliverNowDialog;
  final Function()? previousStep;
  final Function()? nextStep;

  Recipients({
    required this.saveAndSchedule,
    required this.showDeliverNowDialog,
    required this.previousStep,
    required this.nextStep,
  });

  @override
  _RecipientsState createState() => _RecipientsState();
}

class _RecipientsState extends State<Recipients> {
  // Validator object.
  final SlideFormValidators validators = SlideFormValidators();
  Map<String, Map<dynamic, dynamic>>? multiselectItems = {};

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      recipientGroupsSelectableWidget(),
      recipientsSelectableWidget(),
      buttons(),
    ]);
  }

  Widget buttons() {
    return Column(children: [
      ButtonWithBorder(
        title: AppLocalizations().back,
        onTap: widget.previousStep,
      ),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        RawMaterialButton(
            onPressed: widget.saveAndSchedule as void Function()?,
            child: Icon(Icons.calendar_today, color: Colors.white),
            fillColor: Theme.of(context).primaryColor,
            shape: CircleBorder(),
            padding: const EdgeInsets.all(15.0)),
        RawMaterialButton(
            onPressed: widget.showDeliverNowDialog as void Function()?,
            child: Icon(Icons.send, color: Colors.white),
            fillColor: Theme.of(context).primaryColor,
            shape: CircleBorder(),
            padding: const EdgeInsets.all(15.0)),
      ])
    ]);
  }

  Widget recipientGroupsSelectableWidget() {
    String fieldValue = '';
    AppModel()
        .notifications
        .selectedNotification!
        .recipientGroups!
        .forEach((value) {
      String? groupName = AppModel()
          .recipientsGroups
          .recipientGroups[value?.id as int]
          ?.groupName;
      if (groupName != null) {
        if (fieldValue.isEmpty) {
          fieldValue += groupName;
        } else {
          fieldValue += ', $groupName';
        }
      }
    });

    if (fieldValue.length == 0) {
      fieldValue = 'Recipient Groups';
    }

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
                border: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.black)),
                suffixIcon: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
                    child: Icon(Icons.arrow_drop_down, color: Colors.black)))),
      ),
      onTap: () async {
        await showDialog(
          context: context,
          builder: (_) => RecipientGroupsMultiselectDialog(),
        );

        if (mounted) setState(() {});
      },
    );
  }

  Widget recipientsSelectableWidget() {
    int selectedRecipientsCount =
        AppModel().notifications.selectedNotification?.recipients?.length ?? 0;

    String count = '';

    if (selectedRecipientsCount > 0) {
      count = '($selectedRecipientsCount)';
    }
    return custom.FilledButton(
      titleStyle: Theme.of(context)
          .primaryTextTheme
          .titleMedium
          ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
      title: '${AppLocalizations().individualRecipients} $count',
      onTap: () async {
        await showDialog(
          context: context,
          builder: (_) => RecipientsMultiselectDialog(),
        );
        if (mounted) setState(() {});
      },
    );
  }
}
