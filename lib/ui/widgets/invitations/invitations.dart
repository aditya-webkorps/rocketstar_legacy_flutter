import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_invitations.dart';
import 'package:boldcast_v3/ui/widgets/invitations/invitations_styles.dart';
import 'package:boldcast_v3/ui/widgets/invitations/multiselect_item.dart';
import 'package:flutter/material.dart';

class UserInvitationsDialog extends StatefulWidget {
  @override
  _UserInvitationsDialogState createState() => _UserInvitationsDialogState();
}

class _UserInvitationsDialogState extends State<UserInvitationsDialog> {
  late AppLocalizations locals;
  List<UserInvitation?> _selectedInvitations = [];
  final InvitationStyles _styles = InvitationStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          header(),
          invitations(),
          accept(),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: _styles.invitationsHeaderPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              locals.organizationInvitations,
              style: Theme.of(context)
                  .primaryTextTheme
                  .headlineLarge
                  ?.copyWith(color: Theme.of(context).primaryColorDark),
            ),
          )
        ],
      ),
    );
  }

  Widget invitations() {
    return StreamBuilder(
      stream: AppModel().user.userInvitationsStream,
      builder: (BuildContext context,
          AsyncSnapshot<List<UserInvitation?>?> snapshot) {
        if (snapshot.hasData && (snapshot.data!.isNotEmpty)) {
          return Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height *
                  _styles.invitationsDialogMinHeight,
              maxHeight: MediaQuery.of(context).size.height *
                  _styles.invitationsDialogMaxHeight,
            ),
            child: Scrollbar(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    snapshot.data?.length ?? 0,
                    (index) => MultiselectItem(
                      invitation: snapshot.data![index]!,
                      onTap: (_value) {
                        if (_value)
                          _selectedInvitations.add(snapshot.data![index]!);
                        else if (!_value)
                          _selectedInvitations.remove(snapshot.data![index]!);
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return Container();
      },
    );
  }

  Future<void> refreshInvitationsAndAccounts(bool? status) async {
    AppModel().user.getInvitations();
    AppModel().accounts.getAccounts(firstAddAnEmptyStream: true);
    if (status ?? false) {
      AppModel().ui.changePage(removeAll: true);
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    }
  }

  Widget accept() {
    return Container(
      margin: _styles.acceptButtonVerticalMargin,
      child: TextButton(
        onPressed: () async {
          List<int> _identifiers = List.generate(_selectedInvitations.length,
              (index) => _selectedInvitations[index]!.id!);

          AppModel()
              .invitations
              .acceptInvitation(invitations: _identifiers)
              .then(refreshInvitationsAndAccounts);
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: _styles.acceptButtonHorizontalPadding,
            vertical: _styles.acceptButtonVerticalPadding,
          ),
          shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(_styles.acceptButtonBorderRadius)),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          locals.accept.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    locals = AppLocalizations.of(context)!;
    super.didChangeDependencies();
  }
}
