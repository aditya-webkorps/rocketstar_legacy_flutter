import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/widgets/circle_button/circle_button.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:filestack_flutter/filestack_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:boldcast_v3/ui/pages/content/add_folder/add_folder.dart';
import 'package:boldcast_v3/ui/pages/content/content_page_styles.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/files_and_folders.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/model/workspace.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';

import 'files_and_folders/selected_files_inherited_widget.dart';

class ContentPage<T> extends StatefulWidget {
  final bool selectable;
  final bool moveable;
  final List<T>? pickedAssets;
  final List<AssetFolder>? pickedFolders;
  final List<String>? fileTypes;

  ContentPage({
    this.selectable = false,
    this.moveable = false,
    this.fileTypes,
    this.pickedAssets,
    this.pickedFolders,
  });
  @override
  _ContentPageState createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage>
    with TickerProviderStateMixin {
  // Localization object.
  late AppLocalizations locals;

  // Searched folders.
  List<AssetFolder> searchedFolders = [];

  // Searched files.
  List<AssetFile> searchedFiles = [];

  // Loading status.
  bool isLoading = false;

  Map security = {};

  final ContentPageStyles _styles = ContentPageStyles();

  // Scaffold key.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Key for FilesAndFolders.
  final GlobalKey<FoldersAndFilesState> _foldersAndFilesStateKey =
      GlobalKey<FoldersAndFilesState>();

  // Search text editing controller.
  final TextEditingController searchController = TextEditingController();

  // Selected Folder.
  AssetFolder? selectedFolder;

  // Permissions stream subscription object.
  late StreamSubscription permissionsStreamSubscription;

  // Permissions object.
  WorkspacePermission? _permission;

  @override
  void didChangeDependencies() {
    // Initialize localization object.
    super.didChangeDependencies();
    locals = AppLocalizations.of(context)!;
  }

  @override
  void initState() {
    AppModel().ui.changePage(newPage: AppRoutes.content);

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.content];
      if (mounted) setState(() {});
    });

    if (!widget.moveable) getAssetsInfo();

    super.initState();
  }

  @override
  void dispose() {
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.content);
    permissionsStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: DrawerMenu(),
        floatingActionButton: fab(),
        endDrawer: !widget.selectable
            ? EndDrawer(
                onWorkspaceChanged: (bool? status, String newWorkspaceId) {
                  if (mounted && status != null) {
                    setState(() {
                      isLoading = !status;
                    });
                  }
                },
              )
            : null,
        appBar: PreferredSize(
          preferredSize: Size(
              MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
          child: topBar(),
        ),
        body: (_permission?.read ?? false) ? body() : const PermissionMessage(),
      ),
    );
  }

  Widget body() {
    final bool _isEmpty = (AppModel().assets.currentFiles?.isEmpty ?? true) &&
        (AppModel().assets.currentFolders?.isEmpty ?? true) &&
        AppModel().assets.rootFolder?.parentFolder?.id == null;

    String _title = AppLocalizations.of(context)!
        .itLooksLikeYouDontHaveAnyItemsInYourWorkspaces;
    _title = _title.replaceFirst('%%%', locals.content);
    String _subTitle =
        AppLocalizations.of(context)!.wantSomeHelpUploadingYourFiles;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Column(
          children: <Widget>[
            Expanded(
              child: !_isEmpty
                  ? GestureDetector(
                      onTap: () {
                        if (mounted) {
                          selectedFolder = AppModel().assets.rootFolder;
                          _foldersAndFilesStateKey
                              .currentState?.selectedFolder = null;
                          _foldersAndFilesStateKey.currentState?.build(context);
                          setState(() {});
                        }
                      },
                      child: !isLoading
                          ? FoldersAndFiles(
                              key: _foldersAndFilesStateKey,
                              searchedFolders: searchedFolders,
                              searchedFiles: searchedFiles,
                              searchQuery: searchController.text,
                              onFileSelected: onFileSelected,
                              onRootChanged: onRootChanged,
                              onFolderSelectedWhenFoldersIsMovable:
                                  onFolderSelectedWhenFoldersIsMovable,
                              selectable: widget.selectable,
                              pickedAssets: widget.pickedAssets,
                              pickedFolders: widget.pickedFolders,
                              moveable: widget.moveable,
                              fileTypes: widget.fileTypes,
                            )
                          : Container(),
                    )
                  : NoItems(title: _title, subtitle: _subTitle),
            ),
          ],
        ),
        moveableViewButtons(),
        if (isLoading) Dialogs().showLoading()
      ],
    );
  }

  void onRootChanged() {
    if (mounted) {
      setState(() {
        selectedFolder = null;
      });
    }
  }

  Future<void> _moveAsset() async {
    setState(() {
      isLoading = true;
    });
    await AppModel().assets.moveFiles(
          files: widget.pickedAssets as List<AssetFile>,
          folders: widget.pickedFolders,
          parentFolderId: selectedFolder?.id,
        );

    setState(() {
      isLoading = false;
    });

    Navigator.of(context).pop();
  }

  Widget moveableViewButtons() {
    if (!widget.moveable) return _styles.emptyWidget;
    return Padding(
      padding: _styles.movableButtonsPadding,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            FloatingActionButton(
              child: Icon(Icons.check,
                  color: Theme.of(context).scaffoldBackgroundColor),
              heroTag: locals.save,
              backgroundColor: selectedFolder == null
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).primaryColor,
              onPressed: selectedFolder != null ? _moveAsset : null,
            ),
            FloatingActionButton(
              child: Icon(Icons.cancel_outlined,
                  color: Theme.of(context).primaryColor),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              heroTag: locals.cancel,
              onPressed: Navigator.of(context).pop,
            ),
          ],
        ),
      ),
    );
  }

  void onFileSelected(AssetFile? file) {
    if (file != null && widget.selectable) {
      Navigator.of(context).pop(file);
    }
  }

  void onFolderSelectedWhenFoldersIsMovable(AssetFolder? folder) {
    if (mounted) {
      setState(() {
        selectedFolder = folder;
      });
    }
  }

  Widget? fab() {
    if (widget.moveable) return null;
    return AddButton(
      onPressed: _permission?.create ?? false
          ? () {
              showModalBottomSheet(
                context: context,
                builder: (BuildContext context) => bottomSheetContent(),
              );
            }
          : null,
    );
  }

  Widget topBar() {
    return TopBar(
      showBackButton: widget.selectable || widget.moveable ? true : false,
      child: TextField(
        style: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: locals.searchContent,
            hintStyle: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
            prefixIcon: Icon(Icons.search, color: Colors.white)),
        controller: searchController,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget bottomSheetContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: _styles.bottomSheetTitlePadding,
          child: Text(
            locals.createNew,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            CircleButton(
              onTap: addFolderDialog,
              color: Theme.of(context).primaryColor,
              imageName: AppImages.folder,
              title: locals.folder,
            ),
            CircleButton(
              onTap: _upload,
              color: Theme.of(context).primaryColorLight,
              imageName: AppImages.upload,
              title: locals.upload,
            ),
          ],
        ),
      ],
    );
  }

  Future addFolderDialog() async {
    Navigator.of(context).pop();
    Dialogs().showMainDialog(
      expandedByHeight: false,
      content: AddFolder(
        folderIsAdded: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Future _upload() async {
    final Map<Permission, PermissionStatus> status = await [
      Permission.storage,
      Permission.camera,
    ].request();
    final PermissionStatus? storageAccessStatus = status[Permission.storage];
    final PermissionStatus? cameraAccessStatus = status[Permission.camera];
    bool filestackViewWillOpen = false;
    if (Platform.isAndroid &&
        cameraAccessStatus == PermissionStatus.granted &&
        storageAccessStatus == PermissionStatus.granted &&
        security != null) {
      filestackViewWillOpen = true;
    }

    if (Platform.isIOS &&
        storageAccessStatus == PermissionStatus.granted &&
        security != null) {
      filestackViewWillOpen = true;
    }
    if (filestackViewWillOpen) {
      Navigator.of(context).pop();
      String? path;
      Workspace? currentWorkspace;
      SharedPreferences prefs = await SharedPreferences.getInstance();

      int? selectedWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
      Account account = AppModel().accounts.selectedAccount!;
      AppModel().workspaces.workspaces.forEach((Workspace? _workspace) {
        if (account.accountName!.isNotEmpty &&
            _workspace?.id == selectedWorkspaceId) {
          currentWorkspace = _workspace;
        }
      });
      path =
          "/uploads/${account.accountName}/${currentWorkspace?.workspaceName}/";

      if (path.isNotEmpty &&
          security['policy'] != null &&
          security['signature'] != null) {
        final Map map = {"path": path}..addAll(security);
        await FilestackFlutter().launch(
            map: map,
            uploadStatusReceiver: (Map? data) {
              _uploadReceiver(data ?? {}, currentWorkspace);
            });
      }
      isLoading = false;
      if (mounted) setState(() {});
    }
  }

  Future _uploadReceiver(Map data, Workspace? currentWorkspace) async {
    String? handle = data['handle'];

    if (handle != null && currentWorkspace != null) {
      if (mounted)
        setState(() {
          isLoading = true;
        });

      final Map? fileInfo = await AppModel().assets.getUploadedFileMetadata(
            workspaceId: currentWorkspace.id as int?,
            handle: handle,
            policy: security['policy'],
            signature: security['signature'],
          );

      await AppModel().assets.addAsset(fileInfo: fileInfo);
      if (mounted)
        setState(() {
          isLoading = false;
        });
    }
  }

  Future getAssetsInfo() async {
    // Change loading status.
    if (mounted)
      setState(() {
        isLoading = true;
      });

    await AppModel().assets.getFolders();
    await AppModel().assets.getFiles();

    if (!widget.selectable) {
      // Get security.
      AppModel().assets.getSecurity().then((value) {
        if (mounted)
          setState(() {
            security = value ?? {};
          });
      });
    }

    // Change loading status.
    if (mounted)
      setState(() {
        isLoading = false;
      });
  }
}
