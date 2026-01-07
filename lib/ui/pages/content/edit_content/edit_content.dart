import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/content/edit_content/edit_folder.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/ui/pages/content/edit_content/edit_content_styles.dart';

class EditContent extends StatefulWidget {
  final ContentType contentType;
  final AssetFolder? folder;
  final AssetFile? file;

  EditContent({
    required this.contentType,
    this.file,
    this.folder,
  });
  @override
  _EditContentState createState() => _EditContentState();
}

class _EditContentState extends State<EditContent> {
  // Loacalization object.
  late AppLocalizations locals;

  // Loading status.
  bool isLoading = false;

  // Permissions stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Permissions object.
  WorkspacePermission? _permission;

  final EditContentStyles _styles = EditContentStyles();

  @override
  void initState() {
    super.initState();
    locals = AppLocalizations.of(GlobalContext.context)!;
    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.content];
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool _enabledDeleteButton =
        (_permission?.delete ?? false) && !isLoading;
    final bool _enabledUpdateButton =
        (_permission?.update ?? false) && !isLoading;

    return Stack(
      children: <Widget>[
        Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: _styles.headerPaddingHorizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      locals.content,
                      style: Theme.of(context).primaryTextTheme.headlineLarge
                    ),
                  ],
                ),
              ),
              Divider(
                height: _styles.deviderHeight,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: ListTile(
                  leading: Image.asset(AppImages.delete,
                      width: _styles.iconWidth,
                      color: _enabledDeleteButton
                          ? Theme.of(context).secondaryHeaderColor
                          : Theme.of(context).colorScheme.secondary),
                  title: Text(
                    locals.delete,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        color: _enabledDeleteButton
                            ? Theme.of(context).secondaryHeaderColor
                            : Theme.of(context).colorScheme.secondary),
                  ),
                  onTap: _enabledDeleteButton
                      ? () async {
                          // Dialogs().showMainDialog(content: confirmDialog())
                          bool confirmationValue =
                              await Dialogs().showConformationDialog(
                            title: locals.areYouSureYouWantToDeleteThisContent,
                          );

                          if (confirmationValue) delete();
                        }
                      : null,
                ),
              ),
              if (widget.contentType == ContentType.Folder)
                Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: ListTile(
                    leading: Icon(CustomIcons.edit,
                        color: _enabledUpdateButton
                            ? Theme.of(context).secondaryHeaderColor
                            : Theme.of(context).colorScheme.secondary),
                    title: Text(
                      locals.edit,
                      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                          color: _enabledUpdateButton
                              ? Theme.of(context).secondaryHeaderColor
                              : Theme.of(context).colorScheme.secondary),
                    ),
                    onTap: _enabledUpdateButton
                        ? () async {
                            if (widget.folder != null) {
                              Navigator.of(context).pop();
                              Dialogs().showMainDialog(
                                expandedByHeight: false,
                                content: EditFolder(folder: widget.folder!),
                              );
                            }
                          }
                        : null,
                  ),
                ),
              Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: ListTile(
                  leading: Icon(Icons.input_sharp,
                      color: _enabledUpdateButton
                          ? Theme.of(context).secondaryHeaderColor
                          : Theme.of(context).colorScheme.secondary),
                  title: Text(
                    locals.move,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        color: _enabledUpdateButton
                            ? Theme.of(context).secondaryHeaderColor
                            : Theme.of(context).colorScheme.secondary),
                  ),
                  onTap: _enabledUpdateButton
                      ? () async {
                          Navigator.of(context).pop();
                          // await Navigator.of(context).push(
                          //   AppRoutes.contentPage(
                          //     moveable: true,
                          //     pickedAssets: widget.folder ?? widget.file,
                          //   ),
                          // );
                        }
                      : null,
                ),
              ),
              if (widget.contentType == ContentType.File)
                Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: ListTile(
                    leading: Image.asset(AppImages.download,
                        width: _styles.iconWidth,
                        color: Theme.of(context).secondaryHeaderColor),
                    title: Text(
                      locals.download,
                      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                          color: Theme.of(context).secondaryHeaderColor),
                    ),
                    onTap: downloadAsset,
                  ),
                ),
            ],
          ),
        ),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
      ],
    );
  }

  Future downloadAsset() async {
    setState(() {
      isLoading = true;
    });
    // Download asset.
    await AppModel().assets.downloadAsset(file: widget.file!);

    setState(() {
      isLoading = false;
    });
  }

  Future delete() async {
    if (mounted)
      setState(() {
        isLoading = true;
      });
    Navigator.of(context).pop();
    if (ContentType.File == widget.contentType) {
      await AppModel().assets.deleteAsset(file: widget.file!);
    }
    if (ContentType.Folder == widget.contentType) {
      await AppModel().assets.deleteFolder(folder: widget.folder!);
    }
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
    AppModel().assets.rebuild();
  }

  Widget confirmDialog() {
    return Container(
      child: Column(
        children: <Widget>[
          Container(
            alignment: Alignment.centerLeft,
            margin: _styles.deletingContentMarginVertical,
            child: Text(
              locals.deletingContent,
              style: Theme.of(context).primaryTextTheme.headlineLarge
            ),
          ),
          Expanded(
            child: Text(
              locals.areYouSureYouWantToDeleteThisContent,
              textAlign: TextAlign.start,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                  color: Theme.of(context).secondaryHeaderColor,
                  fontWeight: AppThemes.FONTWEIGHT_LIGHT),
            ),
          ),
          AnimatedCrossFade(
            duration: _styles.animationDuration,
            crossFadeState: !isLoading
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: TextButton(
              style: TextButton.styleFrom(
                padding: _styles.createButtonPadding,
                shape: RoundedRectangleBorder(
                  borderRadius: _styles.createButtonBorderRadius,
                ),
                backgroundColor: Theme.of(context).primaryColor,
              ),
              onPressed: delete,
              child: Text(
                locals.confirm.toUpperCase(),
                style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).scaffoldBackgroundColor),
              ),
            ),
            secondChild: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.secondary),
            ),
          ),
        ],
      ),
    );
  }
}
