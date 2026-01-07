import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/users_tab/users_tab_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account_invitation.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';

class MemberTile extends StatefulWidget {
  final UserBasicWithGroup? member;
  final AccountInvitation? invitedUser;
  final num accountId;
  final Function(bool, String) loading;

  MemberTile({
    this.member,
    this.invitedUser,
    required this.accountId,
    required this.loading,
  });
  @override
  _MemberTileState createState() => _MemberTileState();
}

class _MemberTileState extends State<MemberTile> {
  bool userTypeIsMember = false;
  bool userTypeIsInvited = false;
  bool isLoading = false;
  final UsersTabStyles _styles = UsersTabStyles();

  @override
  void initState() {
    super.initState();
    if (widget.invitedUser != null && widget.invitedUser!.id != null)
      userTypeIsInvited = true;

    if (widget.member != null && widget.member!.id != null)
      userTypeIsMember = true;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        circleAvatar(),
        emailSection(),
        trailing(),
      ],
    );
  }

  Widget trailing() {
    Widget widget = Container();
    if (userTypeIsInvited) {
      widget = Row(
        children: <Widget>[
          resendButton(),
          removeButton(),
        ],
      );
    } else if (userTypeIsMember) {
      widget = Text('');
    }
    return widget;
  }

  Widget removeButton() {
    return IconButton(
      icon: Icon(
        Icons.remove_circle,
        color: Theme.of(context).primaryColorDark,
      ),
      onPressed: () async {
        widget.loading(true, 'remove');
        await AppModel()
            .invitations
            .deleteInvitation(invitationId: widget.invitedUser!.id);
        widget.loading(false, 'remove');
      },
    );
  }

  Widget emailSection() {
    String? email;

    if (userTypeIsMember) email = widget.member?.email;
    if (userTypeIsInvited) email = widget.invitedUser?.email;

    return Expanded(
      child: Padding(
        padding: _styles.memberTileEmailSectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              email!,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                  color: Theme.of(context).secondaryHeaderColor),
            ),
            Text(
              userTypeIsInvited
                  ? AppLocalizations.of(context)!.joinedByInvitation
                  : '',
              textAlign: TextAlign.start,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  fontWeight: AppThemes.FONTWEIGHT_LIGHT,
                  color: Theme.of(context).colorScheme.secondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget resendButton() {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minSize: 0,
      pressedOpacity: AppThemes.OPACITY_MIDDLE,
      onPressed: () async {
        widget.loading(true, 'resend');
        await AppModel()
            .invitations
            .resendInvitation(invitationId: widget.invitedUser!.id);
        widget.loading(false, 'resend');
      },
      child: Text(
        AppLocalizations.of(context)!.resend,
        style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            fontWeight: AppThemes.FONTWEIGHT_REGULAR,
            color: Theme.of(context).primaryColor),
      ),
    );
  }

  CircleAvatar circleAvatar() {
    return CircleAvatar(
      backgroundColor: Theme.of(context).hintColor,
      radius: _styles.circleAvatarRadius,
      backgroundImage: NetworkImage(
        userTypeIsMember
            ? widget.member!.picture!
            : '${BoldcastUrls().accountsUrl}${widget.accountId}${BoldcastUrls().logo}',
        headers: {'Authorization': ApiHeaders.authorization},
      ),
    );
  }
}
