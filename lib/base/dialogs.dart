import 'dart:async';

import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'themes.dart';

class Dialogs {
  Widget showLoading({
    Color? color,
  }) {
    MediaQueryData mediaQuery =
        MediaQuery.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    return Container(
      width: mediaQuery.size.width,
      height: mediaQuery.size.height -
          mediaQuery.padding.top -
          mediaQuery.padding.bottom,
      alignment: Alignment.center,
      color: color ??
          Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context)
              .hintColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation(
          Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context)
              .primaryColorDark,
        ),
      ),
    );
  }

  Future<bool> showConformationDialog({
    required String title,
    String? description,
    String? acceptButtonName,
    String? denyButtonName,
  }) {
    acceptButtonName ??= AppLocalizations().confirm.toUpperCase();
    denyButtonName ??= AppLocalizations().no.toUpperCase();
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

    Completer<bool> completer = Completer<bool>();

    showDialog(
      context: context,
      builder: (context) => Container(
        width: MediaQuery.of(context).size.width * 1,
        child: SimpleDialog(
          contentPadding: EdgeInsets.symmetric(vertical: 30, horizontal: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.primaryTextTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).primaryColorDark,
                      fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: description != null
                      ? Text(
                          description,
                          textAlign: TextAlign.center,
                          style: theme.primaryTextTheme.titleMedium?.copyWith(
                              color: Theme.of(context).secondaryHeaderColor),
                        )
                      : Container(),
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          side: BorderSide(
                            color: Theme.of(context).primaryColor, width: 1),
                          backgroundColor: Theme.of(context).primaryColorDark,
                        ),
                        onPressed: () {
                          completer.complete(true);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          child: Text(
                            acceptButtonName!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .primaryTextTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                                    color: Theme.of(context).primaryColor),
                          ),
                        ),
                      ),
                    ),
                    Container(width: 20),
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        onPressed: () {
                          completer.complete(false);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          child: Text(
                            denyButtonName!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .primaryTextTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                                    color: Theme.of(context)
                                        .scaffoldBackgroundColor),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ],
        ),
      ),
    );

    return completer.future;
  }

  void showMessage({
    required String? title,
    String? header,
    Function? close,
    bool showWarningTitle = true,
  }) {
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;

    String? _header;
    if (showWarningTitle) _header = AppLocalizations().warning;
    if (header?.isNotEmpty ?? false) _header = header;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Container(
        width: MediaQuery.of(context).size.width * 1,
        child: SimpleDialog(
          contentPadding: EdgeInsets.symmetric(vertical: 30, horizontal: 15),
          title: _header != null
              ? Text(
                  _header,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .titleLarge
                      ?.copyWith(color: Theme.of(context).primaryColorDark),
                )
              : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  onPressed: () {
                    if (close != null) close();
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    child: Text(
                      AppLocalizations.of(context)!.ok.toUpperCase(),
                      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                          fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                          color: Theme.of(context).scaffoldBackgroundColor),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  showMainDialog({
    required Widget content,
    Function? onCancel,
    EdgeInsets? padding,
    bool expandedByHeight = true,
  }) {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

    showGeneralDialog(
      context: AppKeys.navigatorKey.currentState!.overlay!.context,
      transitionDuration: Duration(milliseconds: 300),
      barrierLabel: 'barrierLabel',
      barrierDismissible: true,
      barrierColor: theme.disabledColor.withOpacity(AppThemes.OPACITY_MIDDLE),
      pageBuilder: (BuildContext context2, anim1, anim2) {
        MediaQueryData mediaQuery = MediaQuery.of(context2);

        bool needsShowInCenter = true;
        if (mediaQuery.viewInsets.bottom != 0 &&
            mediaQuery.orientation == Orientation.landscape) {
          needsShowInCenter = false;
        }

        return Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              FocusScope.of(AppKeys.navigatorKey.currentState!.overlay!.context)
                  .requestFocus(FocusNode());
            },
            child: Container(
              alignment: Alignment.center,
              child: Stack(
                children: <Widget>[
                  AnimatedAlign(
                    duration: Duration(milliseconds: 500),
                    curve: Curves.decelerate,
                    alignment: needsShowInCenter
                        ? Alignment.center
                        : Alignment(0, -0.9),
                    child: Container(
                      padding: padding ??
                          EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      decoration: BoxDecoration(
                        color: Theme.of(context2).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context2)
                                .colorScheme.secondary
                                .withOpacity(AppThemes.OPACITY_MIDDLE),
                            spreadRadius: 2,
                            blurRadius: 10,
                          )
                        ],
                      ),
                      height: expandedByHeight
                          ? MediaQuery.of(context2).size.height * 0.8
                          : null,
                      width: MediaQuery.of(context2).size.width * 0.91,
                      child: content,
                    ),
                  ),
                  Align(
                    alignment: Alignment(0, 0.92),
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Theme.of(context2).primaryColorDark,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        highlightColor: theme.primaryColorDark
                            .withOpacity(AppThemes.OPACITY_MIDDLE),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.close,
                          color: Theme.of(context2).scaffoldBackgroundColor,
                        ),
                        onPressed: () {
                          if (onCancel != null) onCancel();

                          Navigator.of(context2).pop();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<ImageSource?> selectImageSource() {
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;
    final AppLocalizations locals =
        AppLocalizations.of(GlobalContext.context)!;
    Completer<ImageSource> completer = Completer<ImageSource>();
    showDialog(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: Text(
          locals.selectTheImageSource,
          style: Theme.of(context).primaryTextTheme.bodyMedium?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              ),
        ),
        actions: <Widget>[
          CupertinoButton(
            pressedOpacity: AppThemes.OPACITY_MIDDLE,
            child: Text(locals.camera),
            onPressed: () {
              completer.complete(ImageSource.camera);
              Navigator.of(context).pop();
            },
          ),
          CupertinoButton(
            pressedOpacity: AppThemes.OPACITY_MIDDLE,
            child: Text(locals.gallery),
            onPressed: () {
              completer.complete(ImageSource.gallery);
              Navigator.of(context).pop();
            },
          )
        ],
      ),
    );
    return completer.future;
  }
}
