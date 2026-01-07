import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/multiselect_widgets/multiselect_widgets.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/edit_recipient/edit_recipient_styles.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';

class UpdateRecipient extends StatefulWidget {
  final Function(bool) isLoading;

  UpdateRecipient({
    required this.isLoading,
  });

  @override
  _UpdateRecipientState createState() => _UpdateRecipientState();
}

class _UpdateRecipientState extends State<UpdateRecipient> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  bool isLocked = false;
  // Controller.
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();

  RecipientBrief? recipient;

  List<RecipientGroup?> selectedGroups = [];
  String fieldValue = '';

  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  final EditRecipientStyles _styles = EditRecipientStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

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
            _email(),
            _recipientGroupsSelectableWidget(),
            _update(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.updateRecipient,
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

  Widget _email() {
    return TextFormField(
      controller: _emailController,
      enabled: false,
      decoration: InputDecoration(
        labelText: locals.email,
        labelStyle: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: Theme.of(context).secondaryHeaderColor,
            ),
      ),
    );
  }

  Widget _recipientGroupsSelectableWidget() {
    return InkWell(
      child: AbsorbPointer(
        child: TextFormField(
          readOnly: true,
          autovalidateMode: AutovalidateMode.always,
          controller: TextEditingController(text: fieldValue),
          decoration: InputDecoration(
            labelText: locals.recipientGroups,
            labelStyle: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
        ),
      ),
      onTap: () async {
        await showDialog(
          context: context,
          builder: (_) => RecipientGroupsMultiselectDialog(
            selectedGroups: selectedGroups,
            onSave: (List<RecipientGroup?> _groups) {
              fieldValue = '';
              selectedGroups = _groups;
              _groups.forEach((value) {
                String? groupName = AppModel()
                    .recipientsGroups
                    .recipientGroups[value?.id]
                    ?.groupName;
                if (groupName != null) {
                  if (fieldValue.isEmpty) {
                    fieldValue += groupName;
                  } else {
                    fieldValue += ', $groupName';
                  }
                }
              });

              if (mounted) setState(() {});
            },
          ),
        );
        if (mounted) setState(() {});
      },
    );
  }

  Widget _update() {
    return custom.FilledButton(
      title: AppLocalizations.of(context)!.update.toUpperCase(),
      onTap: () async {
        bool formIsValid = _formKey.currentState!.validate();
        if (formIsValid) {
          widget.isLoading(true);
          Navigator.of(context).pop();
          await AppModel().recipients.updateRecipient(
                recipientId: recipient?.id,
                recipientGroups: List.generate(
                    selectedGroups.length, (_) => selectedGroups[_]!.id),
                firstName: _firstnameController.text,
                lastName: _lastnameController.text,
              );
          widget.isLoading(false);
        }
      },
    );
  }

  void init() {
    recipient = AppModel().recipients.selectedRecipient;

    selectedGroups = List.generate(
      recipient!.recipientGroups!.length,
      (_) => AppModel()
          .recipientsGroups
          .recipientGroups[recipient!.recipientGroups![_].id as int],
    );

    selectedGroups.forEach((value) {
      String? groupName =
          AppModel().recipientsGroups.recipientGroups[value?.id]?.groupName;
      if (groupName != null) {
        if (fieldValue.isEmpty) {
          fieldValue += groupName;
        } else {
          fieldValue += ', $groupName';
        }
      }
    });
    _emailController.text = recipient?.streamUser?.email ?? '';
    _firstnameController.text = recipient?.streamUser?.firstName ?? '';
    _lastnameController.text = recipient?.streamUser?.lastName ?? '';
  }

  @override
  void dispose() {
    // Remove selected recipient.
    AppModel().recipients.setRecipient(recipient: null);
    super.dispose();
  }
}
