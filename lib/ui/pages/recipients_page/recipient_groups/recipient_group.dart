import 'dart:async';

import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group_item/recipient_group_item.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/recipient_group_styles.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:rxdart/rxdart.dart';

class RecipientGroupPage extends StatefulWidget {
  final BehaviorSubject<String?> searchStream;
  RecipientGroupPage({required this.searchStream});

  @override
  _RecipientGroupPageState createState() => _RecipientGroupPageState();
}

class _RecipientGroupPageState extends State<RecipientGroupPage> {
  // Localizations object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading value.
  bool isLoading = false;

  StreamSubscription? recipientGroupStreamSubscription;

  Map<int?, RecipientGroup?> recipientGroups = {};

  final RecipientGroupsStyles _styles = RecipientGroupsStyles();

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
    return recipientGroups.isNotEmpty
        ? ListView.separated(
            itemCount: recipientGroups.values.toList().length,
            separatorBuilder: (BuildContext context, int index) => Container(
                height: _styles.separatorHeight,
                color: Theme.of(context).disabledColor),
            padding: _styles.groupListPadding,
            itemBuilder: (BuildContext context, int index) {
              RecipientGroup? _group = recipientGroups.values.toList()[index];
              return Container(
                key: ValueKey('${_group?.id}$index'),
                child: RecipientGroupTile(
                  recipientGroup: _group,
                  isLoading: loadingFunction,
                ),
              );
            },
          )
        : NoItems(
            title: locals.youDontHaveAnyRecipientGroupsInThisWorkspaceYet,
            subtitle: locals.wantSomeHelpOrganizingRecipients,
          );
  }

  void loadingFunction(bool _loadingValue) {
    if (mounted) setState(() => isLoading = _loadingValue);
  }

  void init() async {
    recipientGroups = AppModel().recipientsGroups.recipientGroups;

    recipientGroupStreamSubscription =
        AppModel().recipientsGroups.recipientsGroupsStream.listen((_data) {
      if (mounted) setState(() => recipientGroups = _data);
    });

    // Initialize Search text editing controller.
    widget.searchStream.listen(searchListener);
  }

  @override
  void dispose() {
    recipientGroupStreamSubscription?.cancel();
    super.dispose();
  }

  ///
  /// [searchListener] function listening for `searchController`.
  ///
  /// The function must find `query` matches [RecipientGroup]
  /// by `name` or by `tags`.
  ///
  /// If query is empty, function show all [RecipientGroup]s.
  ///
  /// Function is void.
  ///
  void searchListener(String? _) {
    // Get wuery.
    String query = _!.trim().toLowerCase();

    // If query is empty, show all recipientGroups.
    if (query.isEmpty && mounted) {
      setState(
          () => recipientGroups = AppModel().recipientsGroups.recipientGroups);
      return;
    }

    // Empty object.
    Map<int?, RecipientGroup?> _groups = {};

    /// Get each [RecipientGroup].
    for (RecipientGroup? item
        in AppModel().recipientsGroups.recipientGroups.values.toList()) {
      /// Get groupName
      String groupName = item!.groupName!.trim().toLowerCase();

      // When group name and query has matches, add to [_groups].
      if (groupName.contains(query)) {
        _groups[item.id] = item;
        continue;
      }

      // Get each tag and check matches.
      for (String tag in item.tags as Iterable<String>) {
        // When tag and query has matches, add to [_groups].
        if (tag.contains(query)) {
          _groups[item.id] = item;
          break;
        }
      }
    }

    if (mounted) setState(() => recipientGroups = _groups);
  }
}
