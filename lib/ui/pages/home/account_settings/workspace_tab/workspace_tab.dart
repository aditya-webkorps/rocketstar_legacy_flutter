import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/workspace_tab/workspace_tab_styles.dart';

class WorkspaceTab extends StatefulWidget {
  // Workspaces list.
  final List<Workspace?> workspaces;

  // Account id.
  final num accountId;

  // Loading function.
  final Function(bool, String) showLoading;
  WorkspaceTab({
    required this.workspaces,
    required this.accountId,
    required this.showLoading,
  });

  @override
  _WorkspaceTabState createState() =>
      _WorkspaceTabState(workspaces: workspaces);
}

class _WorkspaceTabState extends State<WorkspaceTab> {
  _WorkspaceTabState({required this.workspaces});

  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  List<Workspace?> workspaces = [];
  late StreamSubscription workspaceStreamSubscription;
  final WorkspaceTabStyles _styles = WorkspaceTabStyles();

  @override
  void initState() {
    super.initState();
    workspaceStreamSubscription =
        AppModel().workspaces.workspacesStream.listen((_) {
      if (mounted && _ != null) {
        workspaces = [];

        _.forEach((_workspace) {
          if (widget.accountId == _workspace?.account.id)
            workspaces.add(_workspace);
        });
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: workspaces.length,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      separatorBuilder: (BuildContext context, int index) {
        return Container(
          height: _styles.listDividerHeight,
          color: Theme.of(context).disabledColor,
        );
      },
      itemBuilder: (BuildContext context, int index) =>
          _workspaceItem(index: index),
    );
  }

  Widget _workspaceItem({required int index}) {
    return Container(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              alignment: Alignment.center,
              child: Row(
                children: <Widget>[
                  Container(
                    height: _styles.workspaceTileImageSize,
                    width: _styles.workspaceTileImageSize,
                    margin: _styles.workspaceTileMargin,
                    child: ClipOval(
                      child: CachedNetworkImage(
                        height: _styles.workspaceTileImageSize,
                        width: _styles.workspaceTileImageSize,
                        fit: BoxFit.cover,
                        imageUrl:
                            '${BoldcastUrls().workspacesUrl}${workspaces[index]?.id}${BoldcastUrls().logo}',
                        httpHeaders: {
                          'Authorization': ApiHeaders.authorization
                        },
                        errorWidget: (_, __, ___) =>
                            Container(color: Theme.of(context).hintColor),
                        placeholder: (_, __) =>
                            Container(color: Theme.of(context).hintColor),
                      ),
                    ),
                  ),
                  Text(workspaces[index]?.workspaceName ?? ''),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.more_vert),
            onPressed: () =>
                Dialogs().showMainDialog(content: editWorkspace(index: index)),
          ),
        ],
      ),
    );
  }

  Widget editWorkspace({
    required int index,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: _styles.headerPaddingHorizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Text(
                  '${locals.workspaces}: ${workspaces[index]?.workspaceName}',
                  overflow: TextOverflow.fade,
                  softWrap: true,
                  style: Theme.of(context).primaryTextTheme.headlineLarge
                ),
              ),
              Expanded(
                child: Image.asset(
                  AppImages.workspace,
                  width: _styles.uploadIconSize,
                  height: _styles.uploadIconSize,
                  color: Theme.of(context).primaryColorDark,
                ),
              )
            ],
          ),
        ),
        _styles.divider,
        edit(workspace: workspaces[index]),
        delete(workspace: workspaces[index]),
      ],
    );
  }

  Widget edit({
    int? index,
    Workspace? workspace,
    TextEditingController? textEditingController,
  }) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
          leading: Icon(
            CustomIcons.edit,
            color: Theme.of(context).secondaryHeaderColor.withOpacity(0.6),
          ),
          title: Text(locals.edit,
              style: Theme.of(context)
                  .primaryTextTheme
                  .titleLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.of(context).push(
              AppRoutes.workspaceEditPage(workspace: workspace),
            );
          }),
    );
  }

  Widget delete({int? index, Workspace? workspace}) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListTile(
          leading: Image.asset(AppImages.deleteLight,
              width: _styles.iconWidth,
              color: Theme.of(context).secondaryHeaderColor.withOpacity(0.6)),
          title: Text(
            locals.delete,
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
          onTap: () async {
            Navigator.of(context).pop();
            widget.showLoading(true, 'workspace_tab');
            await AppModel()
                .workspaces
                .deleteWorkspace(workspaceId: workspace!.id);

            widget.showLoading(false, 'workspace_tab');
          }),
    );
  }

  showEditDialog({
    required TextEditingController textEditingController,
    required num workspaceId,
  }) {
    Dialogs().showMainDialog(
      onCancel: () {},
      content: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Text(
                    AppLocalizations.of(context)!.update,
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
                          controller: textEditingController,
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
                ],
              ),
            ),
          ),
          CupertinoButton(
            child: Text(
              AppLocalizations.of(context)!.update.toUpperCase(),
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
            ),
            color: Theme.of(context).primaryColor,
            borderRadius: _styles.mainBorderRadius,
            padding: EdgeInsets.symmetric(
                horizontal: _styles.dialogButtonHorizontalButton),
            onPressed: () async {
              if (textEditingController.text != null &&
                  textEditingController.text.isNotEmpty) {
                Navigator.of(context).pop();
                widget.showLoading(true, 'workspace_tab');
                await AppModel().workspaces.updateWorkspace(
                  data: {'workspaceName': textEditingController.text},
                  workspaceId: workspaceId,
                );
                widget.showLoading(false, 'workspace_tab');
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    workspaceStreamSubscription.cancel();
    super.dispose();
  }
}
