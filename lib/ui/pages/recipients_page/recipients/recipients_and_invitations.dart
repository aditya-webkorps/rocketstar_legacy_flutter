import 'dart:async';

import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/model/recipient/recipient_invitataion.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_item/recipient_invitation_item.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipient_item/recipient_item.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients/recipients_and_invitations_styles.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:rxdart/rxdart.dart';

class RecipientsAndInvitations extends StatefulWidget {
  final BehaviorSubject<String?> searchStream;
  RecipientsAndInvitations({required this.searchStream});

  @override
  _RecipientsAndInvitationsState createState() =>
      _RecipientsAndInvitationsState();
}

class _RecipientsAndInvitationsState extends State<RecipientsAndInvitations> {
  // Localizations object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading value.
  bool isLoading = false;

  // Subscription object of recipients.
  late StreamSubscription recipientsStreamSubscription;

  // Subscription object of invited recipients.
  late StreamSubscription invitedRecipientsStreamSubscription;

  // List of recipients.
  List<RecipientBrief?> recipients = [];

  // List of invited recipients.
  List<RecipientInvitation?> invitations = [];
  final RecipientsAndInvitationsStyles _styles =
      RecipientsAndInvitationsStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        body(),
        if (isLoading) Dialogs().showLoading(),
      ],
    );
  }

  Widget body() {
    _styles.gridViewCrossAxisCount = _styles.gridViewCrossAxisMinCount;
    _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMaxRatio;
    if (AppModel().ui.deviceIsIpad) {
      _styles.gridViewCrossAxisCount = _styles.gridViewCrossAxisMaxCount;
      _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMinRatio;
      if (MediaQuery.of(context).orientation == Orientation.landscape) {
        _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMaxRatio;
      }
    }
    return recipients.isEmpty && invitations.isEmpty
        ? NoItems(
            title: locals.youDontHaveAnyRecipientsInThisWorkspaceYet,
            subtitle: locals.wantSomeHelpInvitingRecipients)
        : ListView(
            children: [
              Padding(
                padding: _styles.listHeaderPadding,
                child: Text(
                  locals.recipients,
                  style: Theme.of(context).primaryTextTheme.labelSmall?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor,
                        fontWeight: AppThemes.FONTWEIGHT_BOLD,
                      ),
                ),
              ),
              GridView.builder(
                itemCount: recipients.length,
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _styles.gridViewCrossAxisCount,
                  childAspectRatio: _styles.gridViewChildAspectRatio,
                ),
                itemBuilder: (BuildContext context, int index) => Container(
                  key: ValueKey('$index${recipients[index]?.id}'),
                  child: RecipientTile(
                    recipient: recipients[index]!,
                    isLoading: loadingFunction,
                  ),
                ),
              ),
              Padding(
                padding: _styles.listHeaderPadding,
                child: Text(
                  locals.invitations,
                  style: Theme.of(context).primaryTextTheme.labelSmall?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor,
                        fontWeight: AppThemes.FONTWEIGHT_BOLD,
                      ),
                ),
              ),
              GridView.builder(
                itemCount: invitations.length,
                physics: NeverScrollableScrollPhysics(),
                padding: _styles.invitationListPadding,
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _styles.gridViewCrossAxisCount,
                  childAspectRatio: _styles.gridViewChildAspectRatio,
                ),
                itemBuilder: (BuildContext context, int index) => Container(
                  key: ValueKey('$index${invitations[index]?.id}'),
                  child: RecipientInvitationTile(
                    recipient: invitations[index]!,
                    isLoading: loadingFunction,
                  ),
                ),
              ),
            ],
          );
  }

  void loadingFunction(bool _loadingValue) {
    if (mounted) setState(() => isLoading = _loadingValue);
  }

  void init() async {
    recipients = AppModel().recipients.allRecipients;

    recipientsStreamSubscription =
        AppModel().recipients.allRecipientsStream.listen((_data) {
      if (mounted) setState(() => recipients = _data);
    });
    invitedRecipientsStreamSubscription =
        AppModel().recipients.invitationsRecipientStream.listen((_data) {
      if (mounted) setState(() => invitations = _data);
    });

    widget.searchStream.listen((_) {
      _searchRecipient(_);
      _searchInvitedRecipient(_);
    });
  }

  @override
  void dispose() {
    recipientsStreamSubscription.cancel();
    invitedRecipientsStreamSubscription.cancel();
    super.dispose();
  }

  ///
  /// [_searchRecipient] function listening for `searchController`.
  ///
  /// The function must find `query` matches [RecipientBrief]
  /// by `name` or by `tags`.
  ///
  /// If query is empty, function show all [RecipientBrief]s.
  ///
  /// Function is void.
  ///
  void _searchRecipient(String? _) {
    // Get wuery.
    String query = (_ ?? '').trim().toLowerCase();

    // Recipients list.
    List<RecipientBrief?> _allRecipients = [];

    // Get all recipients.
    _allRecipients = AppModel().recipients.allRecipients;

    // If query is empty, show all recipientGroups.
    if (query.isEmpty && mounted) {
      setState(() {
        recipients = _allRecipients;
      });
      return;
    }

    // Empty object.
    List<RecipientBrief> _matches = [];

    /// Get each [RecipientGroup].
    for (RecipientBrief? item in _allRecipients) {
      if (item == null) continue;

      /// Get email
      bool emailHasMatch =
          item.streamUser?.email?.trim().toLowerCase().contains(query) ?? false;
      bool firstnameHasMatch =
          item.streamUser?.firstName?.trim().toLowerCase().contains(query) ??
              false;
      bool lastnameHasMatch =
          item.streamUser?.lastName?.trim().toLowerCase().contains(query) ??
              false;

      // When email, firstname or lastname has matches, add to [_matches].
      if (emailHasMatch || firstnameHasMatch || lastnameHasMatch) {
        _matches.add(item);
        continue;
      }
    }

    if (mounted) {
      setState(() {
        recipients = _matches;
      });
    }
  }

  ///
  /// [_searchInvitedRecipient] function listening for `searchController`.
  ///
  /// The function must find `query` matches [RecipientInvitation]
  /// by `name` or by `tags`.
  ///
  /// If query is empty, function show all [RecipientInvitation]s.
  ///
  /// Function is void.
  ///
  void _searchInvitedRecipient(String? _) {
    // Get wuery.
    String query = (_ ?? '').trim().toLowerCase();

    // Invited Recipients list.
    List<RecipientInvitation?> _allRecipients = [];

    // Get all recipients.
    _allRecipients = AppModel().recipients.invitationsRecipients;

    // If query is empty, show all invitations.
    if (query.isEmpty && mounted) {
      setState(() {
        invitations = _allRecipients;
      });
      return;
    }

    // Empty object.
    List<RecipientInvitation> _matches = [];

    /// Get each [RecipientInvitation].
    for (RecipientInvitation? item in _allRecipients) {
      if (item == null) return;

      /// Get email
      bool emailHasMatch =
          item.email?.trim().toLowerCase().contains(query) ?? false;

      // When email has matches, add to [_matches] list.
      if (emailHasMatch) {
        _matches.add(item);
        continue;
      }
    }

    if (mounted) {
      setState(() {
        invitations = _matches;
      });
    }
  }
}
