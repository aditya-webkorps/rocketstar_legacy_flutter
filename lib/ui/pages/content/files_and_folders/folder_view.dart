import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/ui/pages/content/edit_content/edit_folder.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/files_and_folders_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'selected_files_inherited_widget.dart';

class FolderView extends StatefulWidget {
  final AssetFolder folder;
  final AssetFolder? selectedFolder;
  final Function rootViewChanged;
  final Function onFolderSelectedWhenMovable;
  final Function(AssetFolder)? onFolderSelected;
  final bool selectable;
  final bool moveable;
  final Key? key;

  FolderView({
    required this.folder,
    this.selectedFolder,
    required this.rootViewChanged,
    required this.onFolderSelectedWhenMovable,
    this.onFolderSelected,
    this.selectable = false,
    this.moveable = false,
    this.key,
  }) : super(key: key);

  @override
  _FolderViewState createState() => _FolderViewState();
}

class _FolderViewState extends State<FolderView> {
  late AssetFolder folder;
  late bool selectable;
  late bool moveable;
  bool _isSelected = false;
  final FilesAndFoldersStyles _styles = FilesAndFoldersStyles();

  @override
  void initState() {
    folder = widget.folder;
    selectable = widget.selectable;
    moveable = widget.moveable;
    super.initState();
  }

  @override
  void didUpdateWidget(FolderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mounted) {
      setState(() {
        folder = widget.folder;
        selectable = widget.selectable;
        moveable = widget.moveable;
        _isSelected = widget.selectedFolder?.id == widget.folder.id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _isSelected
          ? Theme.of(context)
              .primaryColorDark
              .withOpacity(AppThemes.OPACITY_HIGH)
          : Theme.of(context).scaffoldBackgroundColor,
      child: InkWell(
        highlightColor: Theme.of(context)
            .primaryColorLight
            .withOpacity(_styles.folderPressedOpacity),
        splashColor: Theme.of(context)
            .primaryColorLight
            .withOpacity(_styles.folderPressedOpacity),
        onDoubleTap: moveable
            ? () {
                AppModel().assets.changeRootFolder(folder);
                widget.rootViewChanged();
              }
            : null,
        onTap: moveable
            ? () {
                widget.onFolderSelectedWhenMovable();
                if (mounted) {
                  setState(() {
                    _isSelected = widget.selectedFolder?.id == widget.folder.id;
                  });
                }
              }
            : () {
                AppModel().assets.changeRootFolder(folder);
                widget.rootViewChanged();
              },
        child: Padding(
          padding: _styles.fileAndFolderIconPadding,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: MediaQuery.of(context).size.width *
                    _styles.folderIconWidthFactor,
                height: MediaQuery.of(context).size.width *
                    _styles.folderIconWidthFactor,
                child: SvgPicture.asset(AppImages.folderContent),
              ),
              Expanded(
                child: Padding(
                  padding: _styles.fileAndFolderNamePadding,
                  child: Text(
                    folder.folderName ?? '',
                    style:
                        Theme.of(context).primaryTextTheme.headlineSmall?.copyWith(
                              fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                              color: _isSelected
                                  ? Theme.of(context).scaffoldBackgroundColor
                                  : Theme.of(context).secondaryHeaderColor,
                            ),
                    maxLines: _styles.assetNameMaxLines,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.edit,
                  color: Theme.of(context).secondaryHeaderColor,
                ),
                onPressed: !selectable && !moveable
                    ? () {
                        Dialogs().showMainDialog(
                          expandedByHeight: false,
                          content: EditFolder(folder: widget.folder),
                        );
                      }
                    : null,
              ),
              Checkbox(
                activeColor: Theme.of(context).primaryColorDark,
                // value: false,
                // onChanged: (bool? status) {},
                value: SelectedFolders.of(context)!.contains(folder: folder),
                onChanged: (bool? status) {
                  if (status == null || moveable) return;
                  if (status) {
                    if (widget.onFolderSelected != null)
                      widget.onFolderSelected!(folder);

                    SelectedFolders.of(context)!.add(folder: folder);
                  } else if (!status) {
                    if (widget.onFolderSelected != null)
                      widget.onFolderSelected!(folder);
                    SelectedFolders.of(context)!.remove(folder: folder);
                  }

                  setState(() {});
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
