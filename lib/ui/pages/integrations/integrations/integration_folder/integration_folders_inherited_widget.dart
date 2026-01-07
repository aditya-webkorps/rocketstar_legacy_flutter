import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/integration_folder.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/subjects.dart';

class IntegrationsFolders extends InheritedWidget {
  static final BehaviorSubject<List<IntegrationFolder>> needUpdate =
      BehaviorSubject<List<IntegrationFolder>>();

  IntegrationsFolders({Key? key, required Widget child})
      : super(child: child, key: key);

  static IntegrationsFolders? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IntegrationsFolders>();

  List<IntegrationFolder> _folders = [];

  IntegrationFolder? _selectedFolder;

  IntegrationFolder? get selectedFolder => _selectedFolder;

  bool get isLoading => _isLoading;
  bool _isLoading = false;
  String? _url;

  void loading(bool value) => _isLoading = value;

  void setSelectedFolder(IntegrationFolder? value) {
    _selectedFolder = value;
    needUpdate.sink.add(_folders);
  }

  List<IntegrationFolder> get folders => _folders;

  void changeFolders(List<IntegrationFolder>? value) {
    _folders = value ?? [];
    setSelectedFolder(null);
  }

  // Folders stack.
  Map<String, List<IntegrationFolder>> _foldersWithParentId = {};
  List<IntegrationFolder> foldersStack = [
    IntegrationFolder.fromMap({'id': 'root', 'name': 'Home'})
  ];

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => true;

  Future<void> getFolders({
    Map<String, dynamic> parameters = const {},
  }) async {
    if (_url == null) return;

    // Show loading.
    loading(true);

    // Update UI
    needUpdate.sink.add(_folders);

    // Get folders.
    var _value = await AppModel()
        .integrations
        .getIntegrationFolders(endpoint: _url!, parameters: parameters);

    // Add folders to the and group by folder Id.
    _foldersWithParentId[parameters['folderId'] ?? foldersStack.first.id] =
        _value;

    // Get selected folder.
    final _currentFolder = _folders.firstWhere(
      (element) => element.id == parameters['folderId'],
      orElse: () => foldersStack.first,
    );

    final bool _alreadyInStack = foldersStack
        .where(
            (element) => element.id != null && element.id == _currentFolder.id)
        .isNotEmpty;

    if (!_alreadyInStack) foldersStack.add(_currentFolder);

    changeFolders(_value);
    loading(false);
  }

  void removeCurrentPage() {
    if (foldersStack.length > 1) foldersStack.removeLast();
    needUpdate.sink.add(_folders);
  }

  void setMainUrl({required String url}) => _url = url.replaceAll(
      '\${workspaceId}',
      '${AppModel().workspaces.selectedWorkspace?.id ?? ''}');
}
