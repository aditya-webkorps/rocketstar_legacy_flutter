import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account_invitation.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/users_tab/member_tile.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/users_tab/users_tab_styles.dart';

class UsersTab extends StatefulWidget {
  final num accountId;
  final Function(bool, String) showLoading;

  UsersTab({required this.accountId, required this.showLoading});

  @override
  _UsersTabState createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  List<UserBasicWithGroup?> users = [];
  List<AccountInvitation?> accountInvitations = [];
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final TextEditingController emailController = TextEditingController();
  final UsersTabStyles _styles = UsersTabStyles();

  @override
  void initState() {
    getAccountUser();
    getInvitations();
    super.initState();
  }

  Future getInvitations() async {
    widget.showLoading(true, 'users_tab');
    final List<AccountInvitation?> _accountInvitations = await AppModel()
        .invitations
        .getInvitations(accountId: widget.accountId);
    if (mounted &&
        _accountInvitations != null &&
        _accountInvitations.isNotEmpty) {
      setState(() {
        accountInvitations = _accountInvitations;
      });
    }
    widget.showLoading(false, 'users_tab');
  }

  Future getAccountUser() async {
    widget.showLoading(true, 'users_tab');
    List<UserBasicWithGroup?> _users =
        await AppModel().accounts.getAccountUsers(id: widget.accountId);

    if (mounted && _users.isNotEmpty) {
      setState(() {
        users = _users;
      });
    }
    widget.showLoading(false, 'users_tab');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Container(
        margin: _styles.contentMargin,
        child: Column(
          children: <Widget>[
            joinSection(),
            membersSection(),
            invitationSection(),
          ],
        ),
      ),
    );
  }

  Widget membersSection() {
    return users.isNotEmpty
        ? Container(
            margin: _styles.membersSectionMargin,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: _styles.membersAndInvitationHeadersMargin,
                  child: Text(
                    locals.members,
                    softWrap: true,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                          fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                          color: Theme.of(context).primaryColorDark,
                        ),
                  ),
                ),
                ListView.separated(
                  itemCount: users.length,
                  itemBuilder: (BuildContext context, int index) {
                    return MemberTile(
                      member: users[index],
                      accountId: widget.accountId,
                      loading: (bool status, type) async {},
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) =>
                      Container(height: _styles.listSeparatorHeight),
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                )
              ],
            ),
          )
        : Container();
  }

  Widget invitationSection() {
    return accountInvitations.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                margin: _styles.membersAndInvitationHeadersMargin,
                child: Text(
                  locals.invitations,
                  softWrap: true,
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).primaryColorDark,
                      ),
                ),
              ),
              ListView.separated(
                itemCount: accountInvitations.length,
                itemBuilder: (BuildContext context, int index) {
                  return MemberTile(
                    invitedUser: accountInvitations[index],
                    accountId: widget.accountId,
                    loading: (bool status, type) async {
                      if (!status && type == 'remove') await getInvitations();
                      widget.showLoading(status, 'users_tab');
                    },
                  );
                },
                separatorBuilder: (BuildContext context, int index) =>
                    Container(height: _styles.listSeparatorHeight),
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
              )
            ],
          )
        : Container();
  }

  Widget joinSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: emailController,
          decoration: InputDecoration(
              labelText: locals.mailAddress,
              alignLabelWithHint: true,
              labelStyle: Theme.of(context).primaryTextTheme.titleMedium),
        ),
        Container(
          margin: _styles.inviteButtonVerticalMargin,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: _styles.inviteButtonVerticalPadding,
                  side: BorderSide(color: Theme.of(context).primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: _styles.mainBorderRadius),
                ),
                child: Text(
                  locals.invite,
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                      color: Theme.of(context).primaryColor),
                ),
                onPressed: () async {
                  if (RegExp(RegularExpressions.email)
                      .hasMatch(emailController.text)) {
                    widget.showLoading(true, 'users_tab');
                    bool needsResend = false;
                    AccountInvitation? initation;
                    for (AccountInvitation? _invitation in accountInvitations) {
                      if (_invitation?.email!.toLowerCase() ==
                          emailController.text.toLowerCase()) {
                        needsResend = true;
                        initation = _invitation;
                        break;
                      }
                    }
                    // If email contains in invitations, resend invitation.
                    if (needsResend && initation?.id != null) {
                      await AppModel()
                          .invitations
                          .resendInvitation(invitationId: initation?.id);
                    }
                    // If email isn't contains in invitations, send invitation.
                    else {
                      await AppModel().invitations.inviteUsetToJoinAccount(
                            email: emailController.text,
                            accountId: widget.accountId,
                          );
                    }

                    emailController.clear();
                    if (!needsResend) await getInvitations();

                    widget.showLoading(false, 'users_tab');
                  } else {
                    Dialogs().showMainDialog(
                        content: Text('Please type email.'), onCancel: () {});
                  }
                },
              )
            ],
          ),
        ),
      ],
    );
  }
}
