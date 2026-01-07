import 'dart:async';

import 'package:boldcast_v3/model/account.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:flutter/material.dart';

import 'package:latlong2/latlong.dart' as coordinatOption;
import 'package:flutter_map/flutter_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/ui/widgets/account_status/account_status.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/system_messages/system_messages.dart';
import 'package:boldcast_v3/ui/widgets/map/map_dialog_tile.dart';
import 'package:boldcast_v3/ui/widgets/map/open_street_map_view.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/playlist_reports.dart';
import 'package:boldcast_v3/model/slides_reports.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/ui/pages/home/pie_chart/pie_chart.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/home/gantt_chart/gantt_chart.dart';
import 'package:boldcast_v3/ui/pages/home/home_styles.dart';
import 'package:boldcast_v3/model/billing/billing_info.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/web_player.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_device.dart';
import 'package:boldcast_v3/ui/pages/devices/register_device/register_virtual_device.dart';
import 'package:boldcast_v3/ui/widgets/badges.dart';
import 'package:boldcast_v3/model/workspace.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  // Theme object.
  final ThemeData theme = Theme.of(GlobalContext.context);

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Management object.
  final AppModel model = AppModel();

  // Loading status.
  bool isLoading = false;
  int all = 0;

  // User object.
  UserPersonal? userPersonal;

  List<Widget> pupularSlides = [];
  List<SlideReportModel> slideReports = [];
  List<SlideReportModel> topTenSlides = [];
  Map<String, double> topTenSlidesMap = {};
  List<PlaylistReportModel> playlistReports = [];
  List<Playlist> completePlaylist = [];
  List<Device?> completeDeviceList = [];
  Map<String?, List<Device>?> _coordinates = {};
  List<bool> markerDialogsOpeningState = [];
  List<Marker> pointList = [];

  final GlobalKey slideChartGlobalKey = GlobalKey();

  BillingInfo? _billingInfo;
  StreamSubscription? _billingInfoStream;

  coordinatOption.LatLng? selectedMarkerCoordinates;
  final HomePageStyles _styles = HomePageStyles();

  @override
  void initState() {
    init();
    initListeners();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      appBar: TopBar(needsGoToHomePageWhenAppLogoIsClicked: false),
      body: body(),
    );
  }

  Widget body() {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                const AccountStatusBar(),
                Padding(
                  padding: _styles.contentPadding,
                  child: Column(children: [
                    systemMessages(),
                    registerDevice(),
                    content()
                  ]),
                ),
              ],
            ),
          ),
        ),
        if (isLoading) Dialogs().showLoading(),
      ],
    );
  }

  Widget systemMessages() {
    String? text;
    int unreadMessages = 0;

    AppModel()
        .reports
        .systemMessagesStream
        .value
        .forEach((element) {
      if (element.read == false) unreadMessages++;
    });

    if (AppModel().reports.systemMessagesStream.value.isEmpty ??
        true) return Container();

    if (unreadMessages > 0) text = unreadMessages.toString();

    return Container(
      padding: _styles.messageIconPadding,
      height: _styles.messageSectionHeight,
      child: GestureDetector(
        onTap: () => Dialogs().showMainDialog(
          content: SystemMessagesWidget(),
          expandedByHeight: false,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: (text?.length ?? 0 * _styles.mailisonStepSize).toDouble(),
              child: Icon(
                Icons.mail_outline,
                size: _styles.messageSectionHeight,
              ),
            ),
            if (text != null)
              Positioned(
                right: _styles.badgeRightPosition,
                top: _styles.badgeTopPosition,
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.all(text.length == 1
                      ? _styles.badgePaddingMax
                      : _styles.badgePaddingMin),
                  child: Text(
                    text,
                    style: Theme.of(context)
                        .primaryTextTheme
                        .titleMedium
                        ?.copyWith(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            fontWeight: AppThemes.FONTWEIGHT_BOLD),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColorDark,
                    borderRadius:
                        text.length == 1 ? null : _styles.badgeBorderRadius,
                    shape:
                        text.length == 1 ? BoxShape.circle : BoxShape.rectangle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget content() {
    return Container(
      margin: _styles.contentMarginVertical,
      child: Column(
        key: slideChartGlobalKey,
        children: <Widget>[
          mapViewCard(),
          GanttChart(date: DateTime.now()),
          if (slideReports.isNotEmpty) popularSlides(),
          if (playlistReports.isNotEmpty) popularPlaylists(),
        ],
      ),
    );
  }

  Widget registerDevice() {
    return custom.FilledButton(
      title: locals.registerPlayer.toUpperCase(),
      onTap: () => Dialogs()
          .showMainDialog(expandedByHeight: false, content: createPlayer()),
    );
  }

  Widget createPlayer() {
    final Text title = Text(
      locals.newPlayer,
      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
            color: Theme.of(context).secondaryHeaderColor,
            fontWeight: AppThemes.FONTWEIGHT_EXTRA_BOLD,
          ),
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [title]..add(
            Column(
              children: List.generate(3, (index) => createPlayerItem(index)),
            ),
          ),
      ),
    );
  }

  Widget createPlayerItem(int type) {
    String _title = '';
    String _description = '';
    String _image = '';
    bool needsEnable = true;

    if (type == 2) {
      needsEnable = (_billingInfo?.subscription?.id == 3 ||
          _billingInfo?.subscription?.id == 4);
    }

    Function _onTap = () {};
    switch (type) {
      case 0:
        _title = locals.physicalPlayer;
        _description = locals.forFireTVAndroidAndOtherPhysicalDevices;
        _image = AppImages.physicalPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: RegisterDevice());
        };
        break;
      case 1:
        _title = locals.virtualPlayer;
        _description = locals.forWindowsAndMacDesktop;
        _image = AppImages.virtualPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: RegisterVirtualDevice());
        };
        break;
      case 2:
        _title = locals.webPlayer;
        _description = locals.forWebsitesIntranetsAndWebPages;
        _image = AppImages.webPlayer;
        _onTap = () {
          Navigator.of(context).pop();
          Dialogs().showMainDialog(content: WebPlayer());
        };
        break;
    }

    return Container(
      padding: _styles.createPlayerItemPadding,
      child: Stack(children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    width: _styles.createPlayerItemBorderWidth,
                    color: Theme.of(context)
                        .disabledColor
                        .withOpacity(AppThemes.OPACITY_LOW),
                  ),
                  shape: _styles.createPlayerItemShape,
                ),
                onPressed: needsEnable ? _onTap as void Function()? : null,
                child: Opacity(
                  opacity: needsEnable ? 1 : AppThemes.OPACITY_MIDDLE,
                  child: Container(
                    alignment: Alignment.center,
                    padding: _styles.createPlayerItemImagePadding,
                    decoration: BoxDecoration(
                      borderRadius: _styles.createPlayerItemShape.borderRadius,
                      color: needsEnable
                          ? Colors.transparent
                          : Theme.of(context)
                              .disabledColor
                              .withOpacity(AppThemes.OPACITY_MIDDLE),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          _title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                color: Theme.of(context).secondaryHeaderColor,
                                fontWeight: AppThemes.FONTWEIGHT_BOLD,
                              ),
                        ),
                        Container(
                          margin: _styles.createPlayerItemImagePadding,
                          child: Image.asset(
                            _image,
                            height: DynamicSize.size(
                              screenWidth: MediaQuery.of(context).size.width,
                              size: _styles.createPlayerImageSize,
                            ),
                            width: DynamicSize.size(
                              screenWidth: MediaQuery.of(context).size.width,
                              size: _styles.createPlayerImageSize,
                            ),
                            alignment: Alignment.center,
                          ),
                        ),
                        Text(
                          _description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleLarge
                              ?.copyWith(
                                color: Theme.of(context).secondaryHeaderColor,
                                fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!needsEnable) const StarBadge(),
      ]),
    );
  }

  Widget popularPlaylists() {
    // Playlists count.
    int playlistsCount = 10;

    if (playlistReports.length < playlistsCount)
      playlistsCount = playlistReports.length;

    // Generate popular playlist widgets.
    List<Widget> playlists = List.generate(playlistsCount,
        (int index) => popularPlaylist(data: playlistReports[index]));

    return playlistItems(playlists: playlists);
  }

  Widget playlistItems({required List<Widget> playlists}) {
    return Column(
      children: <Widget>[
        Container(
          decoration: _styles.playlistDecoration,
          child: Padding(
            padding: _styles.playlistPadding,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: _styles.titleHorizontalPadding,
                    child: Text(
                      locals.topTenChannels,
                      style: theme.primaryTextTheme.headlineLarge?.copyWith(
                          color: theme.primaryColor,
                          fontWeight: AppThemes.FONTWEIGHT_REGULAR),
                    ),
                  ),
                ),
                Padding(
                  padding: _styles.titleHorizontalPadding,
                  child: Text(
                    '${playlistReports.length}',
                    style: theme.primaryTextTheme.headlineLarge?.copyWith(
                        color: theme.primaryTextTheme.headlineLarge?.color,
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR) ?? TextStyle(
                        fontWeight: AppThemes.FONTWEIGHT_REGULAR),
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          margin: _styles.titleTopMargin,
          shape: _styles.cardRadius,
          child: Padding(
            padding: _styles.titleHorizontalPadding,
            child: Column(children: playlists),
          ),
        ),
      ],
    );
  }

  Widget popularPlaylist({required PlaylistReportModel? data, int? index}) {
    final Duration duration = Duration(seconds: data?.value ?? 0);
    final int minutesInSeconds = duration.inSeconds - (duration.inHours * 3600);
    final int parsedMinutes = Duration(seconds: minutesInSeconds).inMinutes;
    String minutes = parsedMinutes.toString();
    String hours = duration.inHours.toString();
    final int currentDuration = duration.inSeconds;
    final int week = Duration(seconds: 7 * 24 * 3600).inSeconds;
    double percentage = currentDuration / week;

    if (minutes.length == 1) minutes = minutes.padLeft(2, '0');
    if (hours.length == 1) hours = hours.padLeft(2, '0');

    return Container(
      margin: _styles.popularPlaylistsVerticalSpacing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () async {
              AppModel().ui.changePage(newPage: AppRoutes.playlists);
              Playlist? _item =
                  await AppModel().playlist.getPlaylist(playlistId: data?.id);
              await Navigator.of(context)
                  .push(AppRoutes.editPlaylist(playlist: _item));
              AppModel()
                  .ui
                  .changePage(remove: true, currentPage: AppRoutes.playlists);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${data?.name}',
                    style: theme.primaryTextTheme.titleLarge?.copyWith(
                      fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                      color: theme.secondaryHeaderColor,
                    ),
                  ),
                ),
                Text(
                  '$hours : $minutes ${locals.hours.toLowerCase()}',
                  style: theme.primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_LIGHT,
                    color: theme.secondaryHeaderColor,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: _styles.popularPlaylistTitleVerticalPadding,
            child: LinearProgressIndicator(
              value: percentage,
              valueColor: AlwaysStoppedAnimation(theme.primaryColor),
              backgroundColor: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget popularSlides() {
    pupularSlides = [];
    topTenSlides = [];
    topTenSlidesMap = {};
    if (slideReports.length > 10) {
      pupularSlides = List.generate(
          9, (int index) => pupularSlideRow(chartData: slideReports[index]));

      int othersValue = 0;

      for (SlideReportModel f in slideReports) {
        int index = slideReports.indexOf(f);
        if (index >= 9) othersValue += f.value;
      }
      final SlideReportModel others =
          SlideReportModel(name: locals.others, value: othersValue);

      pupularSlides.insert(
          pupularSlides.length, pupularSlideRow(chartData: others));
    } else {
      pupularSlides = List.generate(slideReports.length,
          (int index) => pupularSlideRow(chartData: slideReports[index]));
    }

    if (slideReports.length > 10) {
      topTenSlides = List.generate(9, (int index) => slideReports[index]);

      int othersValue = 0;

      for (var index = 9; index < slideReports.length; index++) {
        othersValue += slideReports[index].value;
      }
      final SlideReportModel others =
          SlideReportModel(name: locals.others, value: othersValue);
      topTenSlides.insert(topTenSlides.length, others);
    } else {
      topTenSlides = List.generate(
        slideReports.length,
        (int index) => slideReports[index],
      );
    }

    for (var item in topTenSlides)
      topTenSlidesMap[item.name] = item.value.toDouble();

    Widget child = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: _styles.popularSlidesHorizontalPadding,
                child: popularSlidesList(),
              ),
            ),
          ],
        ),
        Container(
          margin: _styles.chartsVerticalMargin,
          child: PieOutsideLabelChart(topTenSlidesMap),
        ),
      ],
    );

    if (AppModel().ui.deviceIsIpad) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 4,
            child: popularSlidesList(),
          ),
          Expanded(
            flex: 5,
            child: PieOutsideLabelChart(topTenSlidesMap),
          ),
        ],
      );
    }

    return Padding(
      padding: _styles.newestDeviceTileVerticalSpacing,
      child: Column(
        children: <Widget>[
          popularSlidesHeader(),
          Card(
            margin: _styles.titleTopMargin,
            shape: _styles.cardRadius,
            child: child,
          ),
        ],
      ),
    );
  }

  Widget popularSlidesList() {
    return Container(
      margin: _styles.pieChartMargin,
      alignment: Alignment.center,
      width: MediaQuery.of(context).size.width *
          _styles.popularSlidesTableWidthFactor,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: pupularSlides,
      ),
    );
  }

  Widget popularSlidesHeader() {
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border.all(
              color: Theme.of(context)
                  .hintColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
              width: _styles.titleBorderWidth),
          borderRadius: BorderRadius.only(
            topLeft: _styles.titleBorderRadius,
            topRight: _styles.titleBorderRadius,
          ),
          boxShadow: _styles.boxShadow),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: _styles.contentHeadersPaddingVertical,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: _styles.titleHorizontalPadding,
                child: Text(
                  locals.topTenSlides,
                  style: theme.primaryTextTheme.headlineLarge?.copyWith(
                      color: theme.primaryColorLight,
                      fontWeight: AppThemes.FONTWEIGHT_REGULAR),
                ),
              ),
            ),
            Padding(
              padding: _styles.titleHorizontalPadding,
              child: Text(
                '${slideReports.length}',
                style: theme.primaryTextTheme.headlineLarge?.copyWith(
                    color: theme.primaryTextTheme.headlineLarge?.color,
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget pupularSlideRow({required SlideReportModel? chartData}) {
    final String value = (chartData!.value / all * 100).toStringAsFixed(1);
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            Flexible(
              child: Text(
                '${chartData.name}',
                overflow: TextOverflow.ellipsis,
                style: theme.primaryTextTheme.bodyMedium
                    ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
              ),
            ),
            Flexible(
              child: Text(
                '$value %',
                overflow: TextOverflow.ellipsis,
                style: theme.primaryTextTheme.bodyMedium
                    ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_LIGHT),
              ),
            ),
          ],
        ),
        Divider(
          color: Theme.of(context)
              .secondaryHeaderColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
        ),
      ],
    );
  }

  Widget mapViewCard() {
    return Column(
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border.all(
                  color: Theme.of(context)
                      .hintColor
                      .withOpacity(AppThemes.OPACITY_MIDDLE),
                  width: _styles.titleBorderWidth),
              borderRadius: BorderRadius.only(
                topLeft: _styles.titleBorderRadius,
                topRight: _styles.titleBorderRadius,
              ),
              boxShadow: _styles.boxShadow),
          child: Padding(
            padding: _styles.contentHeadersPaddingVertical,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: _styles.titleHorizontalPadding,
                    child: Text(
                      locals.playerStatus,
                      overflow: TextOverflow.ellipsis,
                      style: theme.primaryTextTheme.headlineLarge?.copyWith(
                          color: theme.primaryColorLight,
                          fontWeight: AppThemes.FONTWEIGHT_REGULAR),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          margin: _styles.titleTopMargin,
          shape: _styles.cardRadius,
          child: OpenStreetMapView(
            pointList: pointList,
            dialogColor: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      ],
    );
  }

  void playersStatusStreamListener(_) {
    if (mounted) {
      setState(() {
        _coordinates = _;

        int _keysLength = _coordinates.keys.toList().length;

        if (markerDialogsOpeningState.isEmpty) {
          markerDialogsOpeningState = List.filled(_keysLength, true);
        }

        pointList = List.generate(_keysLength, (pointIndex) {
          List<Device>? devices = _coordinates.values.toList()[pointIndex];
          Device? item;

          if (devices?.isNotEmpty ?? false) item = devices!.first;

          Image icon =
              Image.asset(AppImages.mapMarker, width: _styles.markerSize);

          if (item?.isDisconnected ?? false) {
            icon = Image.asset(AppImages.mapMarker, width: _styles.markerSize);
          } else if (item?.deviceStatus?.id == 2) {
            icon = Image.asset(
              AppImages.mapMarker,
              width: _styles.markerSize,
              color: Theme.of(context).primaryColorLight,
            );
          } else if (item?.deviceStatus?.id == 1) {
            icon = Image.asset(
              AppImages.mapMarker,
              width: _styles.markerSize,
              color: AppThemes.green,
            );
          }

          onTapLogo(bool value) {
            for (var i = 0; i < markerDialogsOpeningState.length; i++) {
              markerDialogsOpeningState[i] = pointIndex == i ? value : true;
            }
            playersStatusStreamListener(_);
          }

          return getMarker(
            lat: item!.latlng!.first,
            lng: item.latlng!.last,
            isOpenDialog: markerDialogsOpeningState[pointIndex],
            onTapLogo: onTapLogo,
            icon: icon,
            dialogContent: List.generate(
              devices?.length ?? 0,
              (index) => MapDialogTile(device: devices![index], icon: icon),
            ),
          );
        });
      });
    }
  }

  // Stream subscription objects.
  late StreamSubscription devicesStreamSubscription;
  late StreamSubscription schedulesStreamSubscription;
  late StreamSubscription slidesReportsStreamSubscription;
  late StreamSubscription playlistReportsStreamSubscription;
  late StreamSubscription systemMessagesStreamSubscription;
  late StreamSubscription playersStatusStreamSubscription;

  @override
  void dispose() {
    devicesStreamSubscription.cancel();
    schedulesStreamSubscription.cancel();
    slidesReportsStreamSubscription.cancel();
    playlistReportsStreamSubscription.cancel();
    systemMessagesStreamSubscription.cancel();
    playersStatusStreamSubscription.cancel();
    _billingInfoStream?.cancel();
    super.dispose();
  }

  void initListeners() {
    devicesStreamSubscription = model.devices.devicesStream.listen((_) {
      if (mounted) setState(() => completeDeviceList = _ ?? []);
    });

    schedulesStreamSubscription = model.schedules.schedulesStream.listen((_) {
      if (mounted) setState(() {});
    });

    slidesReportsStreamSubscription = model.reports.slidesStream.listen((_) {
      if (mounted) slideReports = _;
      all = 0;
      for (var slideReport in slideReports) all += slideReport.value;
      if (mounted) setState(() {});
    });

    playlistReportsStreamSubscription =
        model.reports.playlistStream.listen((_) {
      if (mounted) setState(() => playlistReports = _);
    });

    systemMessagesStreamSubscription =
        model.reports.systemMessagesStream.listen((_) {
      if (mounted) setState(() {});
    });

    _billingInfoStream = AppModel().accounts.billingInfoStream.listen((_) {
      if (mounted) setState(() => _billingInfo = _);
    });

    playersStatusStreamSubscription = AppModel()
        .player
        .playersStatusStream
        .listen(playersStatusStreamListener);
  }

  Future<void> getData() async {
    // Get user accounts.
    List<Account?>? _value = await AppModel().accounts.getAccounts();
    
    if (_value == null) return;

    List<Future> mainData = [
      // Get workspaces.
      AppModel().workspaces.getWorkspaces(),
    ];

    if (AppModel().user.userPersonalStream.value?.id == null) {
      mainData.add(
        // Get user info.
        AppModel().user.getUserInformation(),
      );
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? currentWorkspaceId =
        prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    await Future.wait(mainData);

    // check to see if we have access to the workspace in storage keys
    // if not, set it to null and don't try to load anything
    final List<Workspace?> workspaces = AppModel().workspaces.workspaces;
    final List<Account?> accounts = AppModel().accounts.accounts;

    bool found = false;
    for (Workspace? workspace in workspaces) {
      if (currentWorkspaceId == workspace?.id) {
        found = true;
        break;
      }
    }

    if (!found && accounts.isNotEmpty && accounts.first?.id != null) {
      for (Location _workspace in accounts.first?.workspaces ?? []) {
        if (_workspace.id != null) {
          await prefs.setInt(
              StorageKeys.CURRENT_WORKSPACE_ID, _workspace.id!.toInt());
          await prefs.setInt(
              StorageKeys.CURRENT_ACCOUNT_ID, accounts.first!.id!.toInt());
          await Future.wait(mainData);
          found = true;
          break;
        }
      }
    }

    if (found) {
      await Future.wait([
        // Get devices.
        AppModel().devices.getDevicesByWorkspaceId(),

        // Get Permissions.
        AppModel().workspaces.getPermissions(),

        // Get Device Groups.
        AppModel().devicesGroups.getDevicesGroupsByWorkspaceId(),

        // Get playlists.
        AppModel().playlist.getPlaylistsByWorkspaceId(),

        // Get schedules.
        AppModel().schedules.getSchedulesByWorkspaceId(),

        // Get player status.
        AppModel().player.getPlayerStatusByWorkspaceId(),

        // Get workspace timeline.
        AppModel().reports.getWorkspaceTimeline(),

        // Get Home Page reports.
        AppModel().reports.getSlideReportsByWorkspaceId(),

        // Get popular slides.
        AppModel().reports.getPlaylistReportsByWorkspaceId(),

        // Get system messages.
        AppModel().reports.getSystemMessages(),

        // Get recipients groups
        AppModel().recipientsGroups.getRecipientsGroups(),

        // Get All recipients.
        AppModel().recipients.getRecipients(),

        // Get recipients invitations.
        AppModel().recipients.getInvitationsRecipients(),

        // Get invitations.
        AppModel().user.getInvitations(),

        // Get groups recipients.
        AppModel().recipients.getGroupsRecipients(),

        // Get connection.
        AppModel().workspaces.getConnections(),

        // Get notifications
        AppModel().notifications.getNotifications(),

        // Get Workspace integrations.
        AppModel().integrations.getWorkspaceIntegrations(),

        // Initialize Push notification.
        AppModel().onesignal.initialize(),
      ]);
    }
  }

  Future<void> init() async {
    AppModel().ui.changePage(newPage: AppRoutes.home);
    // Get user data.
    getData();
  }
}
