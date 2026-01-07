import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/content/add_folder/add_folder_styles.dart';

class AddFolder extends StatefulWidget {
  final Function? folderIsAdded;

  AddFolder({this.folderIsAdded});
  @override
  _AddFolderState createState() => _AddFolderState();
}

class _AddFolderState extends State<AddFolder> {
// Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Add folder text editing controller.
  final TextEditingController addFolderController = TextEditingController();

  // Loading status.
  bool isLoading = false;

  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final AddFolderStyles _styles = AddFolderStyles();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        header(),
        form(),
        createButton(),
      ],
    );
  }

  Widget createButton() {
    return Container(
      margin: _styles.crateButtonTopPadding,
      child: AnimatedCrossFade(
        duration:
            Duration(milliseconds: _styles.animationDurationInMilliseconds),
        crossFadeState:
            !isLoading ? CrossFadeState.showFirst : CrossFadeState.showSecond,
        firstChild: TextButton(
          onPressed: !isLoading
              ? () {
                  bool validationState = _formKey.currentState!.validate();
                  if (validationState) {
                    _createFolder(folderName: addFolderController.text);
                  }
                }
              : null,
          style: TextButton.styleFrom(
            padding: _styles.createButtonPadding,
            shape: RoundedRectangleBorder(
                borderRadius: _styles.createButtonBorderRadius),
            backgroundColor: Theme.of(context).primaryColor,
          ),
          child: Text(
            locals.create.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).scaffoldBackgroundColor),
          ),
        ),
        secondChild: Container(
          margin: _styles.loadingPaddingAll,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Theme.of(context).primaryColor),
          ),
        ),
      ),
    );
  }

  Widget form() {
    return Form(
      key: _formKey,
      child: TextFormField(
        controller: addFolderController,
        decoration: InputDecoration(
          labelText: locals.name.toUpperCase(),
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
        validator: (_) {
          return addFolderController.text.isEmpty
              ? locals.folderNameCannotBeEmpty
              : null;
        },
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: _styles.headerPaddingHorizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.createFolder,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Image.asset(
            AppImages.folder,
            width: _styles.folderIconSize,
            height: _styles.folderIconSize,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Future _createFolder({
    required String folderName,
  }) async {
    if (mounted)
      setState(() {
        isLoading = true;
      });
    await AppModel().assets.addFolder(folderName: folderName);
    Navigator.of(context).pop();
    widget.folderIsAdded!();
  }
}
