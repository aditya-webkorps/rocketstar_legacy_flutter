import 'package:boldcast_v3/ui/pages/recipients_page/recipients/edit_recipient/edit_recipient_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';

class AddRecipient extends StatefulWidget {
  final Function(bool) isLoading;

  AddRecipient({
    required this.isLoading,
  });

  @override
  _AddRecipientState createState() => _AddRecipientState();
}

class _AddRecipientState extends State<AddRecipient> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  bool isLocked = false;
  // Tag's controller.
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();

  RecipientBrief? recipient;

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
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _header(),
            _email(),
            _firstname(),
            _lastname(),
            _addRecipient(),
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
            locals.addRecipient,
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
      validator: (_) =>
          (RegExp(RegularExpressions.email).hasMatch(_emailController.text))
              ? null
              : locals.pleaseEnterValidEmail,
      decoration: InputDecoration(
        labelText: locals.email,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
    );
  }

  Widget _lastname() {
    return TextFormField(
      controller: _lastnameController,
      decoration: InputDecoration(
        labelText: locals.lastname,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) {
        return _lastnameController.text.trim().isNotEmpty
            ? null
            : locals.lastNameCannotBeEmpty;
      },
    );
  }

  Widget _firstname() {
    return TextFormField(
      controller: _firstnameController,
      decoration: InputDecoration(
        labelText: locals.firstname,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) => _firstnameController.text.trim().isNotEmpty
          ? null
          : locals.firstNameCannotBeEmpty,
    );
  }

  Widget _addRecipient() {
    return Padding(
      padding: _styles.updateButtonPadding,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: _styles.mainBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context)!.addRecipient.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
        ),
        onPressed: () async {
          bool formIsValid = _formKey.currentState!.validate();
          if (formIsValid) {
            // Show loading
            widget.isLoading(true);

            // Close bottom dioalog.
            Navigator.of(context).pop();

            // Add recipient.
            await AppModel().recipients.addRecipient(
                  recipientGroupId:
                      AppModel().recipientsGroups.selectedRecipientGroup!.id,
                  firstName: _firstnameController.text,
                  lastName: _lastnameController.text,
                  email: _emailController.text,
                );

            // Hide dialog.
            widget.isLoading(false);
          }
        },
      ),
    );
  }

  void init() {
    recipient = AppModel().recipients.selectedRecipient;
  }
}
