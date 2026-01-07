import 'dart:async';
import 'dart:io';

import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/user_basic_with_group.dart';
import 'package:boldcast_v3/model/workspace.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/workspace_tab/workspace_tab.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/account_settings_page_styles.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/add_workspace_dialog.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/billing_page/billing_page.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/users_tab/users_tab.dart';

class AccountSettingsPage extends StatefulWidget {
  final num accountId;
  AccountSettingsPage({required this.accountId});

  @override
  _AccountSettingsPageState createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage>
    with TickerProviderStateMixin {
  Account? account;

  // Selected image.
  File? selectedAccountImage;

  // Loading status.
  bool isLoading = false;

  // Current tab index.
  int tabIndex = 0;

  // Tab controller.
  late TabController tabController;

  // Workspeses list.
  List<Workspace?> workspaces = [];

  // Account Company name text editing controller.
  final TextEditingController accountCompanyNameController =
      TextEditingController();

  // Account name text editing controller.
  final TextEditingController accountNameController = TextEditingController();

  // Global key.
  final GlobalKey _globalKey = GlobalKey();

  Offset? globalOffset;

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  String? selectedUserEmail;

  // Users list.
  List<UserBasicWithGroup?> users = [];

  Timer? timer;

  final AccountSettingStyles _styles = AccountSettingStyles();

  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 500),
        () => AppModel().ui.changePage(newPage: AppRoutes.accountSettings));
    getWorkspaces();
    getAccountUsers();

    // Initialize tab controller.
    tabController =
        TabController(initialIndex: tabIndex, length: 3, vsync: this);

    getAccount();
    Future.delayed(Duration(milliseconds: 300), () async {
      final RenderBox _box =
          _globalKey.currentContext!.findRenderObject() as RenderBox;
      final Offset _globalOffset = _box.localToGlobal(Offset.zero);
      globalOffset = _globalOffset;
      if (mounted) setState(() {});
    });
    super.initState();
  }

  Future getAccountUsers() async {
    final List<UserBasicWithGroup?> _users =
        await AppModel().accounts.getAccountUsers(id: widget.accountId);
    users = _users;
    if (mounted) setState(() {});
  }

  Future getWorkspaces() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final List<Workspace?>? _workspaces = await AppModel()
        .workspaces
        .getWorkspacesWithAccountId(id: widget.accountId);
    workspaces = _workspaces ?? [];

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future getAccount() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
      account = await AppModel()
          .accounts
          .getAccountWithId(accountId: widget.accountId);
      setState(() {
        isLoading = false;
        accountNameController.text = account?.accountName ?? '';
        accountNameController.addListener(nameTextFieldListener);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(
        origin: 'Account',
        accountId: widget.accountId.toInt(),
      ),
      appBar: PreferredSize(
        preferredSize: Size(
            MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
        child: TopBar(),
      ),
      floatingActionButton: fab(),
      body: Stack(
        children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  pageHeader(),
                  tabs(),
                ],
              ),
            ),
          ),
          if (isLoading) Dialogs().showLoading(),
        ],
      ),
    );
  }

  Widget fab() {
    return tabIndex == 0
        ? AddButton(
            onPressed: () {
              List<DropdownMenuItem> dropdownMenu = [];
              users.forEach(
                (user) {
                  DropdownMenuItem item = DropdownMenuItem(
                    child: Text(user?.email ?? ''),
                    value: user,
                  );
                  dropdownMenu.add(item);
                },
              );
              return Dialogs().showMainDialog(
                content: AddWorkspaceDialogContent(
                  dropdownMenu: dropdownMenu,
                  account: account,
                  loadingFn: (bool loadingStatus, String origin) async {
                    if (mounted) {
                      if (!loadingStatus) {
                        await getWorkspaces();
                      }
                      setState(() {
                        isLoading = loadingStatus;
                      });
                    }
                  },
                ),
                onCancel: () {},
              );
            },
          )
        : Container();
  }

  Widget tabs() {
    final List<Tab> tabs = [
      Tab(text: locals.workspaces),
      Tab(text: locals.users),
      Tab(text: locals.billing),
    ];
    return Column(
      key: _globalKey,
      children: <Widget>[
        Container(
          height: _styles.tabsSectionHeight,
          margin: _styles.tabsSectionMarginVertical,
          child: TabBar(
            tabs: tabs,
            controller: tabController,
            indicatorColor: Theme.of(context).primaryColorLight,
            labelColor: Theme.of(context).secondaryHeaderColor,
            labelStyle: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
            onTap: (int index) {
              tabIndex = index;
              if (mounted) setState(() {});
            },
          ),
        ),
        tabView() ?? Container(),
      ],
    );
  }

  Widget? tabView() {
    Widget? tab;

    switch (tabController.index) {
      case 0:
        tab = WorkspaceTab(
          accountId: widget.accountId,
          workspaces: workspaces,
          showLoading: showLoadingFn,
        );
        break;
      case 1:
        tab = UsersTab(
          accountId: widget.accountId,
          showLoading: showLoadingFn,
        );
        break;
      case 2:
        tab = BillingPage(
          accountId: widget.accountId,
          showLoading: showLoadingFn,
        );
        break;
    }
    return tab;
  }

  Future showLoadingFn(bool status, String origin) async {
    if (status) {
      Future.delayed(Duration.zero, () {
        if (mounted)
          setState(() {
            isLoading = true;
          });
      });
    } else if (!status) {
      if (origin == 'workspace_tab') {
        await getAccount();
        await getWorkspaces();
      }
      Future.delayed(Duration.zero, () {
        if (mounted)
          setState(() {
            isLoading = false;
          });
      });
    }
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
        controller: accountNameController,
        decoration: InputDecoration(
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
        style: Theme.of(context)
            .primaryTextTheme
            .labelLarge
            ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
      ),
    );
  }

  Widget headerDescription() {
    return Container(
      width: MediaQuery.of(context).size.width *
          _styles.headerTextFieldsWidthFactor,
      margin: _styles.headerTextFieldsMarginVertical,
      child: TextField(
        textAlign: TextAlign.center,
        controller: accountCompanyNameController,
        decoration: InputDecoration(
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
        style: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
              color: Theme.of(context).scaffoldBackgroundColor,
              fontWeight: AppThemes.FONTWEIGHT_LIGHT,
            ),
      ),
    );
  }

  Future pickAndSaveImage() async {
    // Pick image source
    final ImageSource? imageSource = await Dialogs().selectImageSource();

    if (mounted) {
      // Show loading.
      setState(() {
        isLoading = true;
      });
    }

    // Pick image.
    if (imageSource != null && mounted) {
      final XFile? _file =
          await ImagePicker().pickImage(source: imageSource);
      if (_file != null) {
        setState(() {
          selectedAccountImage = File(_file.path);
        });
      }
    }
    // Update account logo.
    if (selectedAccountImage != null) {
      await AppModel()
          .accounts
          .updateAccountLogo(account: account, file: selectedAccountImage);
      selectedAccountImage = null;
    }

    if (mounted) {
      // Hide loading.
      setState(() {
        isLoading = false;
      });
    }

    return;
  }

  Widget headerImage() {
    num imageSize = DynamicSize.accountImageSize(
      size: _styles.headerImageSize,
      screenWidth: MediaQuery.of(context).size.width,
    );

    Widget accountImage = Container();

    if (account?.id != null) {
      accountImage = ClipOval(
        child: CachedNetworkImage(
          imageUrl:
              '${BoldcastUrls().accountsUrl}${widget.accountId}${BoldcastUrls().logo}',
          httpHeaders: {'Authorization': ApiHeaders.authorization},
          fit: BoxFit.cover,
          errorWidget: (_, ___, __) =>
              Container(color: Theme.of(context).hintColor),
          placeholder: (_, __) => Container(color: Theme.of(context).hintColor),
        ),
      );
    }

    if (selectedAccountImage != null) {
      accountImage = Image.file(
        selectedAccountImage!,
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
    if (timer != null) timer!.cancel();

    timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (accountNameController.text.isNotEmpty ||
          accountCompanyNameController.text.isNotEmpty) {
        final Map<String, String> data = {
          "accountName": accountNameController.text,
          "company": accountCompanyNameController.text
        };
        AppModel().accounts.updateAccount(account: account!, data: data);
      }

      timer!.cancel();
    });
  }

  @override
  void dispose() {
    AppModel()
        .ui
        .changePage(remove: true, currentPage: AppRoutes.accountSettings);
    super.dispose();
  }
}
