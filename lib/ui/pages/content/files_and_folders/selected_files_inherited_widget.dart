import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/subjects.dart';

class SelectedFiles extends InheritedWidget {
  List<AssetFile> selectedFiles = [];

  static final BehaviorSubject<List<AssetFile>> needUpdate =
      BehaviorSubject<List<AssetFile>>();

  SelectedFiles({Key? key, required Widget child})
      : super(child: child, key: key);

  List<AssetFile> remove({required AssetFile file}) {
    selectedFiles.remove(file);
    needUpdate.sink.add(selectedFiles);
    return selectedFiles;
  }

  List<AssetFile> removeAll() {
    selectedFiles = [];
    needUpdate.sink.add(selectedFiles);
    return selectedFiles;
  }

  List<AssetFile> removeAllAndAddFile({required AssetFile file}) {
    selectedFiles = [file];
    needUpdate.sink.add(selectedFiles);
    return selectedFiles;
  }

  List<AssetFile> add({required AssetFile file}) {
    selectedFiles.add(file);
    needUpdate.sink.add(selectedFiles);
    return selectedFiles;
  }

  bool contains({required AssetFile file}) =>
      selectedFiles.where((element) => element.id == file.id).isNotEmpty;

  static SelectedFiles? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectedFiles>();

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => true;
}

class SelectedFolders extends InheritedWidget {
  List<AssetFolder> selectedFolders = [];

  static final BehaviorSubject<List<AssetFolder>> needUpdate =
      BehaviorSubject<List<AssetFolder>>();

  SelectedFolders({Key? key, required Widget child})
      : super(child: child, key: key);

  List<AssetFolder> remove({required AssetFolder folder}) {
    selectedFolders.remove(folder);
    needUpdate.sink.add(selectedFolders);
    return selectedFolders;
  }

  List<AssetFolder> removeAll() {
    selectedFolders = [];
    needUpdate.sink.add(selectedFolders);
    return selectedFolders;
  }

  List<AssetFolder> removeAllAndAddFile({required AssetFolder folder}) {
    selectedFolders = [folder];
    needUpdate.sink.add(selectedFolders);
    return selectedFolders;
  }

  List<AssetFolder> add({required AssetFolder folder}) {
    selectedFolders.add(folder);
    needUpdate.sink.add(selectedFolders);
    return selectedFolders;
  }

  bool contains({required AssetFolder folder}) =>
      selectedFolders.where((element) => element.id == folder.id).isNotEmpty;

  static SelectedFolders? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectedFolders>();

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => true;
}
