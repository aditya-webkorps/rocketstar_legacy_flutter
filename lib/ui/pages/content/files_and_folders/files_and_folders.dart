import 'dart:async';

import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/breadcrumbs.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/selectable_file_action.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/selected_files_inherited_widget.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/file_view.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/folder_view.dart';

class FoldersAndFiles<T> extends StatefulWidget {
  final List<AssetFolder>? searchedFolders;
  final List<AssetFile>? searchedFiles;
  final String? searchQuery;
  final Function(AssetFile)? onFileSelected;
  final Function onRootChanged;
  final List<T>? pickedAssets;
  final List<AssetFolder>? pickedFolders;
  final Function(AssetFolder)? onFolderSelectedWhenFoldersIsMovable;
  final bool selectable;
  final bool moveable;
  final List<String>? fileTypes;

  FoldersAndFiles({
    Key? key,
    this.searchedFolders,
    this.searchedFiles,
    this.pickedAssets,
    this.pickedFolders,
    this.searchQuery,
    required this.onFileSelected,
    required this.onRootChanged,
    this.onFolderSelectedWhenFoldersIsMovable,
    this.selectable = false,
    this.moveable = false,
    this.fileTypes,
  }) : super(key: key);

  @override
  FoldersAndFilesState createState() => FoldersAndFilesState();
}

class FoldersAndFilesState extends State<FoldersAndFiles> {
  late StreamSubscription rebuildSubscription;
  late StreamSubscription selectSubscription;
  late StreamSubscription selectFolderSubscription;
  AssetFolder? selectedFolder;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    selectSubscription = SelectedFiles.needUpdate.listen((value) {
      setState(() {});
    });
    selectFolderSubscription = SelectedFolders.needUpdate.listen((value) {
      setState(() {});
    });
    rebuildSubscription = AppModel().assets.assetsNeedRebuild.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get folders.
    List<AssetFolder?> currentFolders = AppModel().assets.currentFolders ?? [];

    // Get files.
    List<AssetFile?> currentFiles = AppModel().assets.currentFiles ?? [];

    // Get items count.
    int gridItemsCount = currentFolders.length + currentFiles.length;

    // If search field is not empty.
    if (widget.searchQuery != null) {
      currentFolders = currentFolders.where((_folder) {
        // Find matching folders.
        if (_folder!.folderName!.toLowerCase().contains(widget.searchQuery!)) {
          return true;
        }
        return false;
      }).toList();
      currentFiles = currentFiles.where((_file) {
        // Find matching files.
        if (_file!.assetName!.toLowerCase().contains(widget.searchQuery!)) {
          return true;
        }
        return false;
      }).toList();
    }

    List<int?> _fileIdentifiers = List.generate(
      widget.pickedAssets?.length ?? 0,
      (index) => widget.pickedAssets?[index].id,
    );

    List<int?> _folderIdentifiers = List.generate(
      widget.pickedFolders?.length ?? 0,
      (index) => widget.pickedFolders?[index].id,
    );

    currentFiles.removeWhere(
      (element) => widget.moveable && _fileIdentifiers.contains(element?.id),
    );

    currentFolders.removeWhere(
      (element) => _folderIdentifiers.contains(element?.id),
    );

    gridItemsCount = currentFiles.length + currentFolders.length;

    return Stack(
      children: [
        Column(
          children: <Widget>[
            BreadCrumbs(onTap: (_) {
              widget.onRootChanged();
              if (mounted) setState(() {});
            }),
            if (SelectedFiles.of(context)!.selectedFiles.isNotEmpty ||
                SelectedFolders.of(context)!.selectedFolders.isNotEmpty)
              SelectableFileAction(isLoading: (_) {
                if (mounted)
                  setState(() {
                    isLoading = _;
                  });
              }),
            _contentView(
              gridItemsCount: gridItemsCount,
              currentFolders: currentFolders,
              currentFiles: currentFiles,
            )
          ],
        ),
        if (isLoading) Dialogs().showLoading()
      ],
    );
  }

  Widget _contentView({
    required int gridItemsCount,
    required List<AssetFolder?> currentFolders,
    required List<AssetFile?> currentFiles,
  }) {
    if (currentFolders.isEmpty && currentFiles.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            AppLocalizations.of(context)!.noResultsFound,
            style: Theme.of(context)
                .primaryTextTheme
                .labelLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: gridItemsCount,
        itemBuilder: (BuildContext contex, int index) {
          Widget child = Container();
          if (index < currentFolders.length) {
            child = FolderView(
              key: ValueKey(currentFolders[index]?.id),
              folder: currentFolders[index]!,
              selectable: widget.selectable,
              moveable: widget.moveable,
              selectedFolder: selectedFolder,
              onFolderSelected: (folder) {},
              onFolderSelectedWhenMovable: () {
                if (mounted) {
                  setState(() {
                    selectedFolder = currentFolders[index];
                  });
                }
                if (widget.onFolderSelectedWhenFoldersIsMovable != null &&
                    currentFolders[index] != null) {
                  widget.onFolderSelectedWhenFoldersIsMovable!(
                      currentFolders[index]!);
                }
              },
              rootViewChanged: () {
                if (mounted) setState(() {});
                widget.onRootChanged();
              },
            );
          } else {
            AssetFile? _file = currentFiles[index - currentFolders.length];
            if (_file == null) return child;
            child = FileView(
              file: _file,
              key: ValueKey(_file.id),
              moveable: widget.moveable,
              onFileSelected: (widget.fileTypes ?? [])
                      .contains(_file.assetExtension!.split('/').last)
                  ? widget.onFileSelected
                  : null,
              selectable: widget.selectable,
            );
          }
          return child;
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    rebuildSubscription.cancel();
    selectSubscription.cancel();
    selectFolderSubscription.cancel();
  }
}
