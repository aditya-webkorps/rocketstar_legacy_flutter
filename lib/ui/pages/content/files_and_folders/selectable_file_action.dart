import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/base/routes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/selected_files_inherited_widget.dart';
import 'package:flutter/material.dart';

class SelectableFileAction extends StatelessWidget {
  final Function(bool) isLoading;

  const SelectableFileAction({
    Key? key,
    required this.isLoading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: Icon(Icons.remove_circle_outline_rounded),
          onPressed: () async {
            bool _value = await Dialogs().showConformationDialog(
              title: AppLocalizations.of(context)!
                  .areYouSureYouWantToDeleteThisContent,
            );

            if (_value) {
              isLoading(true);
              await AppModel().assets.deleteAssets(
                    files: SelectedFiles.of(context)?.selectedFiles ?? [],
                    folders: SelectedFolders.of(context)?.selectedFolders ?? [],
                  );

              SelectedFiles.of(context)?.removeAll();
              SelectedFolders.of(context)?.removeAll();
              isLoading(false);
            }
          },
        ),
        IconButton(
          icon: Icon(Icons.drive_file_move),
          onPressed: () async {
            Navigator.of(context)
                .push(
              AppRoutes.contentPage(
                moveable: true,
                pickedFolders: SelectedFolders.of(context)?.selectedFolders,
                pickedAssets: SelectedFiles.of(context)?.selectedFiles,
              ),
            )
                .then(
              (value) {
                SelectedFolders.of(context)?.removeAll();
                SelectedFiles.of(context)?.removeAll();
              },
            );
          },
        ),
      ],
    );
  }
}
