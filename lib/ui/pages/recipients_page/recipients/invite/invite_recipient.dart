import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/add_recipient_group/add_recipient_group_styles.dart';
import 'package:boldcast_v3/ui/pages/streams_page/widgets/add_stream/steps/multiselect_widgets/multiselect_widgets.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';

class InviteRecipient extends StatefulWidget {
  final Function(bool) isLoading;

  InviteRecipient({required this.isLoading});

  @override
  _InviteRecipientState createState() => _InviteRecipientState();
}

class _InviteRecipientState extends State<InviteRecipient> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Email controller.
  final TextEditingController _emailController = TextEditingController();

  // Selected groups.
  List<RecipientGroup?> selectedGroups = [];

  String fieldValue = '';

  // Form key.
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  final AddRecipientGroupStyles _styles = AddRecipientGroupStyles();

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
            _create(),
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
            locals.inviteRecipient,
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
      decoration: InputDecoration(
        labelText: locals.email,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) => _emailController.text.trim().isNotEmpty
          ? null
          : locals.emailNameCannotBeEmpty,
    );
  }

  Widget _create() {
    return Padding(
      padding: _styles.updateButtonPadding,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: _styles.mainBorderRadius,
          ),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context)!.create.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
        ),
        onPressed: () async {
          bool formIsValid = _formKey.currentState!.validate();
          if (formIsValid) {
            widget.isLoading(true);
            Navigator.of(context).pop();
            await AppModel().recipients.sendInvitation(
                  email: _emailController.text,
                  groups: selectedGroups.map((_) => _?.id).toList(),
                );
            widget.isLoading(false);
          }
        },
      ),
    );
  }

  Widget _recipientGroupsSelectableWidget() {
    bool groupsIsEmpty = AppModel().recipientsGroups.recipientGroups.isEmpty;
    AppModel().notifications.selectedNotification?.recipientGroups ??
        [].forEach(
          (value) {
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
          },
        );

    return InkWell(
      child: AbsorbPointer(
        child: TextFormField(
          readOnly: true,
          autovalidateMode: AutovalidateMode.always,
          enabled: !groupsIsEmpty,
          controller: TextEditingController(text: fieldValue),
          decoration: InputDecoration(
            labelText: locals.recipientGroups,
            labelStyle: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context)
                      .secondaryHeaderColor
                      .withOpacity(groupsIsEmpty ? AppThemes.OPACITY_LOW : 1),
                ),
          ),
        ),
      ),
      onTap: () async {
        if (!groupsIsEmpty) {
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
        }

        if (mounted) setState(() {});
      },
    );
  }
}
