import 'dart:async';

import 'package:boldcast_v3/model/workspace_permission.dart';
import 'package:boldcast_v3/ui/pages/schedules/assign_schedule/assign_schedule.dart';
import 'package:boldcast_v3/ui/widgets/circle_button/circle_button.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:boldcast_v3/ui/widgets/permission/permissionMessage.dart';
import 'package:flutter/material.dart';

import 'package:sliding_up_panel/sliding_up_panel.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/ui/pages/home/gantt_chart/gantt_chart.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedule_tile/schedule_tile.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedules_styles.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/reorderable_list_view.dart';
import 'package:boldcast_v3/ui/widgets/account_status/account_status.dart';

class SchedulesPage extends StatefulWidget {
  @override
  _SchedulesPageState createState() => _SchedulesPageState();
}

class _SchedulesPageState extends State<SchedulesPage> {
  bool isLoading = false;

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Subscription objects.
  late StreamSubscription schedulesStreamSubscription;
  late StreamSubscription permissionsStreamSubscription;

  // All schedules and orderesScedules.
  List<Schedule?> schedules = [];
  List<Map<String, int?>>? orderedSchedules = [];

  final ScrollController reorderableListController = ScrollController();
  PanelController? panelController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScheduleStyles _styles = ScheduleStyles();
  WorkspacePermission? _permission;

  // Search text editing controller.
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    searchController.addListener(_searchFieldHandler);
    AppModel().ui.changePage(newPage: AppRoutes.schedules);
    getSchedules();

    // Listen permissions stream.
    permissionsStreamSubscription = AppModel()
        .workspaces
        .permissionsStream
        .listen((Map<String, WorkspacePermission?>? _permissions) {
      _permission = _permissions?[AppRoutes.schedules];
      if (mounted) setState(() {});
    });
    schedulesStreamSubscription = AppModel()
        .schedules
        .schedulesStream
        .listen((List<Schedule?>? _schedules) {
      if (mounted) setState(() => schedules = _schedules ?? []);
    });
    super.initState();
  }

  void updateScheuleKeys() {}

  @override
  Widget build(BuildContext context) {
    String _title = locals.itLooksLikeYouDontHaveAnyItemsInYourWorkspaces;
    _title = _title.replaceFirst('%%%', locals.schedules);
    String _subtitle = locals.wantSomeHelpSettingUpYourFirstItem;
    _subtitle = _subtitle.replaceFirst(
        '%%%', locals.schedules.substring(0, locals.schedules.length - 1));

    return Scaffold(
      key: _scaffoldKey,
      floatingActionButton: fab(),
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      appBar: topBar(),
      body: !(_permission?.read ?? true)
          ? const PermissionMessage()
          : schedules.isNotEmpty
              ? SlidingUpPanel(
                  panelSnapping: true,
                  parallaxEnabled: true,
                  controller: panelController,
                  minHeight: MediaQuery.of(context).size.height *
                      _styles.bottomSheetMinHeightFactor,
                  maxHeight: MediaQuery.of(context).size.height *
                      _styles.bottomSheetMaxHeightFactor,
                  body: Align(
                    alignment: Alignment.topCenter,
                    child: GanttChart(date: DateTime.now()),
                  ),
                  panel: Align(
                    alignment: Alignment.bottomCenter,
                    child: body(controller: reorderableListController),
                  ),
                )
              : NoItems(title: _title, subtitle: _subtitle),
    );
  }

  Widget body({required ScrollController? controller}) {
    if (schedules.isEmpty) return Container();

    return Column(
      children: <Widget>[
        const AccountStatusBar(),
        Container(
          height: _styles.dranHandleSectionHeight,
          color: Theme.of(context).scaffoldBackgroundColor,
          alignment: Alignment.center,
          child: Icon(
            Icons.drag_handle,
            color: Theme.of(context).secondaryHeaderColor,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => await getSchedules(showLoading: false),
            child: CustomReorderableListView(
              controller: controller,
              physics: ClampingScrollPhysics(),
              onReorder: (int oldIndex, int newIndex) {
                if (newIndex > oldIndex) newIndex--;
                // Selected schedule.
                Schedule? schedule = schedules[oldIndex];

                // Remove old index.
                schedules.removeAt(oldIndex);

                // Insert new index.
                schedules.insert(newIndex, schedule);

                // Emptying order numbers.
                orderedSchedules = [];

                schedules.forEach((_schedule) {
                  // Get index.
                  int index = schedules.indexOf(_schedule);

                  // Added reordered schedule into reorder object.
                  orderedSchedules!
                      .add({"id": _schedule!.id, "positionNumber": index});
                });

                // Reorder schedules
                AppModel()
                    .schedules
                    .reorderSchedules(reorderedData: orderedSchedules);
                if (mounted) {
                  // Change state.
                  setState(() {});
                }
              },
              children: List.generate(
                schedules.length,
                (int index) => Container(
                  key: ValueKey(
                    '${schedules[index]?.scheduleName}${schedules[index]?.id}',
                  ),
                  child: ScheduleTile(
                      schedule: schedules[index],
                      permission: _permission,
                      isLoading: (bool _isLoading) {
                        if (mounted) setState(() => isLoading = _isLoading);
                      }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  PreferredSize topBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appbarPreferredSize),
      child: TopBar(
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
        ),
      ),
    );
  }

  Widget fab() {
    return AddButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (BuildContext context) => bottomSheetContent(),
        );
      },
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
              onTap: _permission?.update ?? false
                  ? () {
                      Navigator.of(context).pop();
                      Dialogs().showMainDialog(
                          expandedByHeight: false,
                          content: AssignSchedule(),
                          onCancel: () =>
                              AppModel().schedules.getSchedulesByWorkspaceId());
                    }
                  : null,
              color: Theme.of(context).primaryColor,
              imageName: AppImages.assignASchedule,
              title: locals.assignASchedule,
            ),
            CircleButton(
              onTap: _permission?.create ?? false
                  ? () {
                      Navigator.of(context).pop();
                      Navigator.of(context)
                          .push(AppRoutes.editSchedule(schedule: null));
                    }
                  : null,
              color: Theme.of(context).primaryColorDark,
              imageName: AppImages.createSchedule,
              title: locals.createSchedule,
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    schedulesStreamSubscription.cancel();
    permissionsStreamSubscription.cancel();
    searchController.removeListener(_searchFieldHandler);
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.schedules);
    super.dispose();
  }

  void _searchFieldHandler() {
    if (mounted) {
      String _query = searchController.text.trim().toLowerCase();

      if (_query.isEmpty) {
        schedules =
            AppModel().schedules.schedulesStream.value ?? [];
      } else if (_query.isNotEmpty) {
        List<Schedule?> _schedules = [];
        AppModel()
            .schedules
            .schedulesStream
            .value
            ?.forEach((item) {
          if ((item?.scheduleName?.toLowerCase() ?? '').contains(_query))
            _schedules.add(item);
        });
        schedules = _schedules;
      }

      if (mounted) setState(() {});
    }
  }

  Future<void> getSchedules({showLoading = true}) async {
    if (showLoading && mounted) setState(() => isLoading = true);

    await Future.wait([
      AppModel().playlist.getPlaylistsByWorkspaceId(),
      AppModel().schedules.getSchedulesByWorkspaceId(),
      AppModel().devices.getDevicesByWorkspaceId(),
    ]);

    if (showLoading && mounted) setState(() => isLoading = false);
  }
}
