import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/account_settings_page_styles.dart';

class AddWorkspaceDialogContent extends StatefulWidget {
  final List<DropdownMenuItem> dropdownMenu;
  final Account? account;
  final Function(bool, String) loadingFn;

  AddWorkspaceDialogContent({
    this.dropdownMenu = const [],
    required this.account,
    required this.loadingFn,
  });

  @override
  _AddWorkspaceDialogContentState createState() =>
      _AddWorkspaceDialogContentState();
}

class _AddWorkspaceDialogContentState extends State<AddWorkspaceDialogContent> {
  // Selected member.
  UserBasicWithGroup? selectedMember;

  // New workspace name text editing controller.
  final TextEditingController newWorkspaceNameController =
      TextEditingController();

  final AccountSettingStyles _styles = AccountSettingStyles();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                Text(
                  AppLocalizations.of(context)!.newWorkspace,
                  style: Theme.of(context).primaryTextTheme.headlineLarge
                ),
                Container(
                  margin: _styles.dialogInputVerticalSpace,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppLocalizations.of(context)!
                            .workspaceName
                            .toUpperCase(),
                        style: Theme.of(context).primaryTextTheme.bodySmall,
                        textAlign: TextAlign.left,
                      ),
                      TextField(
                        controller: newWorkspaceNameController,
                        decoration: InputDecoration(
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context).primaryColorDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: _styles.dialogInputVerticalSpace,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppLocalizations.of(context)!.users,
                        style: Theme.of(context).primaryTextTheme.bodySmall,
                        textAlign: TextAlign.left,
                      ),
                      DropdownButton(
                        value: selectedMember,
                        items: widget.dropdownMenu,
                        underline: Container(
                            height: 1, color: Theme.of(context).colorScheme.secondary),
                        isExpanded: true,
                        onChanged: (dynamic _member) {
                          if (mounted)
                            setState(() {
                              selectedMember = _member;
                            });
                        },
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        CupertinoButton(
          child: Text(
            AppLocalizations.of(context)!.create.toUpperCase(),
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          color: Theme.of(context).primaryColor,
          borderRadius: _styles.mainBorderRadius,
          padding: EdgeInsets.symmetric(
              horizontal: _styles.dialogButtonHorizontalButton),
          onPressed: () async {
            if (newWorkspaceNameController.text.isNotEmpty) {
              Navigator.of(context).pop();

              widget.loadingFn(true, 'add_workspace');

              await AppModel().workspaces.addWorkspace(
                    accountId: widget.account!.id,
                    workspaceName: newWorkspaceNameController.text,
                    member: selectedMember,
                  );
              widget.loadingFn(false, 'add_workspace');
            }
          },
        ),
      ],
    );
  }
}
