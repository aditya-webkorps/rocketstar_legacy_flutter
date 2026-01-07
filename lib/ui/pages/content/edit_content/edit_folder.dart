import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/ui/pages/content/edit_content/edit_folder_styles.dart';

class EditFolder extends StatefulWidget {
  final AssetFolder folder;
  EditFolder({required this.folder});

  @override
  _EditFolderState createState() => _EditFolderState();
}

class _EditFolderState extends State<EditFolder> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _folderNameController = TextEditingController();
  bool isLoading = false;
  final EditFolderStyles _styles = EditFolderStyles();

  @override
  void initState() {
    _folderNameController.text = widget.folder.folderName ?? '';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.editFolder ?? '',
                style: Theme.of(context)
                    .primaryTextTheme
                    .headlineMedium
                    ?.copyWith(color: Theme.of(context).primaryColorDark),
              ),
            ],
          ),
          TextFormField(
            validator: (_) {
              return _folderNameController.text.isEmpty
                  ? AppLocalizations.of(context)?.folderNameCannotBeEmpty
                  : null;
            },
            onChanged: (_) {
              setState(() {
                _formKey.currentState?.validate();
              });
            },
            controller: _folderNameController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)?.folderName,
              labelStyle: Theme.of(context).primaryTextTheme.bodySmall,
            ),
          ),
          Container(
            padding: _styles.updateButtonPadding,
            width: MediaQuery.of(context).size.width *
                _styles.updateButtonWidthFactor,
            child: TextButton(
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: _styles.updateButtonBorderRadius),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: _formKey.currentState?.validate() ?? false
                      ? null
                      : Theme.of(context).colorScheme.secondary,
                ),
                child: Text(
                  AppLocalizations.of(context)!.update.toUpperCase(),
                  style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                ),
                onPressed: _formKey.currentState?.validate() ?? false
                    ? _update
                    : null),
          )
        ],
      ),
    );
  }

  Future<void> _update() async {
    AppModel().assets.updateFolder(
          folderName: _folderNameController.text,
          folder: widget.folder,
        );
    Navigator.of(context).pop();
  }
}
