import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/model/user_basic.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';
import 'package:boldcast_v3/model/workspace.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:boldcast_v3/ui/pages/home/workspace_edit_page/workspace_edit_page_styles.dart';

class WorkspaceEditPage extends StatefulWidget {
  final Workspace? workspace;
  WorkspaceEditPage({required this.workspace});

  @override
  _WorkspaceEditPageState createState() =>
      _WorkspaceEditPageState(workspace: workspace);
}

class _WorkspaceEditPageState extends State<WorkspaceEditPage>
    with TickerProviderStateMixin {
  _WorkspaceEditPageState({required this.workspace});

  // Selected sorkspace.
  Workspace? workspace;

  // Loading status.
  bool isLoading = false;

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // workspace name text editing controller.
  final TextEditingController workspaceNameController = TextEditingController();

  // Selected new member object.
  UserBasicWithGroup? selectedNewMember;

  // Account users list.
  List<UserBasicWithGroup?> accountUsers = [];

  // Workspace members list.
  List<UserBasic> workspaceMembers = [];

  Timer? timer;

  File? selectedImage;

  List<String?> existingEmails = [];

  final WorkspaceEditStyles _styles = WorkspaceEditStyles();

  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 500), () {
      AppModel().ui.changePage(newPage: AppRoutes.workspaceEdit);
    });
    // Get account users.
    getAccountUsers();

    // Get workspace members.
    getWorkpaceMembers();

    // Initialize worksapce name controllers.
    workspaceNameController.text = workspace?.workspaceName ?? '';
    workspaceNameController.addListener(nameTextFieldListener);

    super.initState();
  }

  Future<void> getWorkpaceMembers() async {
    if (mounted) {
      // Show loading.
      setState(() {
        isLoading = true;
      });
    }

    // Get workspace members.
    workspaceMembers = await AppModel()
        .workspaces
        .getWorkspaceMembers(workspaceId: workspace!.id);

    workspaceMembers.forEach((_) => existingEmails.add(_.email));

    if (mounted) {
      // Hide loading
      setState(() {
        isLoading = false;
      });
    }
  }

  Future getAccountUsers() async {
    // get account users.
    List<UserBasicWithGroup?> _users =
        await AppModel().accounts.getAccountUsers(id: workspace?.account.id);
    if (mounted) {
      // Change state.
      setState(() {
        accountUsers = _users;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(
        workspaceId: widget.workspace?.id as int?,
        origin: 'Workspace',
      ),
      appBar: PreferredSize(
        preferredSize: Size(
            MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
        child: TopBar(),
      ),
      body: Stack(
        children: <Widget>[
          content(),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget content() {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            pageHeader(),
            addMemberSection(),
            members(),
          ],
        ),
      ),
    );
  }

  Widget members() {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: workspaceMembers.length,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        UserBasic _user = workspaceMembers[index];
        return memberTile(user: _user);
      },
    );
  }

  Widget memberTile({required UserBasic user}) {
    return Container(
      height: _styles.memberTileHeight,
      margin: EdgeInsets.symmetric(horizontal: _styles.headerMarginHorizontal),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: _styles.memberAvatarRadius,
            backgroundImage: NetworkImage(
              user.picture!,
              headers: {'Authorization': ApiHeaders.authorization},
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: _styles.emailSectionHorizontalPadding,
                  child: Text(user.email!),
                ),
              ],
            ),
          ),
          CupertinoButton(
            pressedOpacity: AppThemes.OPACITY_MIDDLE,
            padding: EdgeInsets.zero,
            minSize: 0,
            child: Text(
              locals.remove.toUpperCase(),
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            onPressed: () async {
              if (mounted) {
                setState(() {
                  isLoading = true;
                });
              }

              await AppModel()
                  .workspaces
                  .removeMember(memberId: user.id, workspaceId: workspace!.id);
              await getWorkpaceMembers();
              if (mounted) {
                setState(() {
                  isLoading = false;
                });
              }
            },
          )
        ],
      ),
    );
  }

  Widget addMemberSection() {
    List<DropdownMenuItem<UserBasicWithGroup>> dropdownMenu = [];

    accountUsers
      ..forEach(
        (user) {
          DropdownMenuItem<UserBasicWithGroup> item =
              DropdownMenuItem<UserBasicWithGroup>(
            child: Container(
              child: Text(user?.email ?? ''),
            ),
            value: user,
          );
          dropdownMenu.add(item);
        },
      );

    return Container(
      margin: _styles.addMemberSectionMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          DropdownButton<UserBasicWithGroup>(
            value: selectedNewMember,
            items: dropdownMenu,
            disabledHint: Container(),
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
            underline: Container(
              height: _styles.dropdownUnderlineHeight,
              color: Theme.of(context).colorScheme.secondary,
            ),
            isExpanded: true,
            onChanged: (UserBasicWithGroup? _user) {
              if (existingEmails.contains(_user!.email)) {
                Dialogs().showMessage(
                  showWarningTitle: false,
                  title:
                      '${_user.email} ${locals.emailAlreadyContainsInMembersList}',
                );
              } else {
                selectedNewMember = _user;
                if (mounted) setState(() {});
              }
            },
          ),
          Container(
            margin: _styles.addMemberButtonVerticalMargin,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Theme.of(context).primaryColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: _styles.mainBorderRadius),
                  ),
                  onPressed: selectedNewMember != null
                      ? () async {
                          // Show loading
                          if (mounted) {
                            setState(() {
                              isLoading = true;
                            });
                          }

                          // Add Member request.
                          await AppModel().workspaces.addMember(
                            data: {
                              'members': [
                                {'id': selectedNewMember!.id}
                              ]
                            },
                            workspaceId: workspace!.id,
                          );
                          // Get members
                          await getWorkpaceMembers();

                          selectedNewMember = null;

                          if (mounted) {
                            // Hide loading.
                            setState(() {
                              isLoading = false;
                            });
                          }
                        }
                      : null,
                  child: Text(
                    locals.addMember.toUpperCase(),
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                        color: Theme.of(context).primaryColor),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget pageHeader() {
    return Stack(
      children: <Widget>[
        Container(
          height: _styles.pageHeaderHeight,
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: DynamicSize.margin(
              screenWidth: MediaQuery.of(context).size.width,
              margin: _styles.headerMarginHorizontal,
            ),
          ),
          decoration: BoxDecoration(
            gradient: AppThemes.horizontalGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: _styles.headerCardBorderRadius,
              bottomRight: _styles.headerCardBorderRadius,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              headerImage(),
              headerName(),
              // headerDescription(),
            ],
          ),
        ),
      ],
    );
  }

  Widget headerName() {
    return Container(
      width: MediaQuery.of(context).size.width *
          _styles.headerTextFieldsWidthFactor,
      margin: _styles.headerTextFieldsMarginVertical,
      child: TextField(
        textAlign: TextAlign.center,
        controller: workspaceNameController,
        decoration: InputDecoration(
          fillColor: Theme.of(context).indicatorColor,
          disabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              width: _styles.headerInputBorderWidth,
              color: Theme.of(context).secondaryHeaderColor,
            ),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              width: _styles.headerInputBorderWidth,
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          contentPadding: _styles.headerInputContentPaddingBottom,
        ),
        style: Theme.of(context).primaryTextTheme.labelLarge?.copyWith(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
      ),
    );
  }

  Widget headerImage() {
    final num imageSize = DynamicSize.accountImageSize(
      size: _styles.headerImageSize,
      screenWidth: MediaQuery.of(context).size.width,
    );

    Widget accountImage = Container();

    if (widget.workspace?.id != null) {
      accountImage = ClipOval(
        child: CachedNetworkImage(
          imageUrl:
              '${BoldcastUrls().workspacesUrl}${widget.workspace!.id}${BoldcastUrls().logo}',
          httpHeaders: {'Authorization': ApiHeaders.authorization},
          fit: BoxFit.cover,
          errorWidget: (_, ___, __) =>
              Container(color: Theme.of(context).hintColor),
          placeholder: (_, __) => Container(color: Theme.of(context).hintColor),
        ),
      );
    }

    if (selectedImage != null) {
      accountImage = Image.file(
        selectedImage!,
        fit: BoxFit.cover,
        alignment: Alignment.center,
      );
    }
    return Container(
      width: imageSize as double?,
      height: imageSize as double?,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context)
            .secondaryHeaderColor
            .withOpacity(AppThemes.OPACITY_LOW),
      ),
      child: ClipOval(
        child: GestureDetector(
          onTap: pickAndSaveImage,
          child: Stack(
            children: <Widget>[
              Positioned(
                top: _styles.imagePostionsAll,
                bottom: _styles.imagePostionsAll,
                left: _styles.imagePostionsAll,
                right: _styles.imagePostionsAll,
                child: accountImage,
              ),
              Positioned(
                bottom: _styles.changeImageBottonBottomPosition,
                right: _styles.changeImageBottonRightPosition,
                left: _styles.changeImageBottonLeftPosition,
                child: Container(
                  color:
                      Colors.transparent.withOpacity(AppThemes.OPACITY_MIDDLE),
                  height: _styles.changeImageBottonHeight,
                  child: Icon(
                    Icons.edit,
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void nameTextFieldListener() {
    if (timer != null) {
      timer!.cancel();
    }
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (workspaceNameController.text.isNotEmpty) {
        if (workspaceNameController.text != workspace!.workspaceName) {
          AppModel().workspaces.updateWorkspace(
            data: {'workspaceName': workspaceNameController.text},
            workspaceId: workspace!.id,
          );
        }
      }
      timer!.cancel();
    });
  }

  Future pickAndSaveImage() async {
    // Pick image source
    ImageSource? imageSource = await Dialogs().selectImageSource();

    if (mounted) {
      // Show loading.
      setState(() {
        isLoading = true;
      });
    }

    // Pick image.
    if (imageSource != null && mounted) {
      XFile? _file = await ImagePicker().pickImage(source: imageSource);

      if (_file?.path != null) {
        setState(() {
          selectedImage = File(_file!.path);
        });
      }
    }

    if (selectedImage != null) {
      // Update account logo.
      await AppModel().workspaces.updateWorkspaceLogo(
            workspace: widget.workspace,
            file: selectedImage,
          );
      selectedImage = null;
    }
    if (mounted) {
      // Hide loading.
      setState(() {
        isLoading = false;
      });
    }

    return;
  }

  @override
  void dispose() {
    AppModel()
        .ui
        .changePage(remove: true, currentPage: AppRoutes.workspaceEdit);

    super.dispose();
  }
}
