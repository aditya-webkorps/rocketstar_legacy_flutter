import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/slide_schedule.dart';
import 'package:boldcast_v3/model/slide_schedule_state.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/make_announcement/make_announcement_styles.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/make_announcement/schedule_item.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import "package:boldcast_v3/ui/widgets/buttons/filled_button.dart" as custom;
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:flutter/material.dart';

class MakeAnnouncement extends StatefulWidget {
  final Slide slide;
  MakeAnnouncement({required this.slide});

  @override
  MakeAnnouncementState createState() => MakeAnnouncementState();
}

class MakeAnnouncementState extends State<MakeAnnouncement> {
  // List of slide schedules.
  List<SlideSchedule> schedules = [];

  // Loading value.
  bool isLoading = false;

  // Style object.
  final MakeAnnouncementStyle _styles = MakeAnnouncementStyle();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      floatingActionButton: fab(),
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      body: body(),
    );
  }

  Widget body() {
    return Stack(
      children: [
        Column(
          children: [
            _description(),
            _draggableSection(),
          ],
        ),
        Align(
          child: _saveButton(),
          alignment: Alignment.bottomCenter,
        ),
        isLoading ? Dialogs().showLoading() : Container()
      ],
    );
  }

  Widget _saveButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        custom.FilledButton(
          title: AppLocalizations().save,
          onTap: () async {
            if (mounted) {
              setState(() {
                isLoading = true;
              });
            }
            final bool updated = await AppModel().slide.updateSlide(
                  slide: widget.slide.copyWith(schedules: schedules),
                );

            if (updated) widget.slide.schedules = schedules;

            if (mounted) {
              setState(() {
                isLoading = false;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _draggableSection() {
    return Expanded(
      child: ListView.builder(
        padding: _styles.listViewPadding,
        itemBuilder: (context, int index) => Container(
          key: ValueKey(
              "${schedules[index].id}${schedules[index].stateTimestamp}"),
          child: ScheduleItem(
              schedule: schedules[index],
              onRemove: (SlideSchedule? _schedule) {
                if (mounted) setState(() => schedules.removeAt(index));
              },
              onChange: (SlideSchedule? _schedule) {
                if (mounted) setState(() => schedules[index] = _schedule!);
              }),
        ),
        itemCount: schedules.length,
      ),
    );
  }

  Widget _description() {
    return Container(
      margin: _styles.headerMargin,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppLocalizations().anAnnouncementAllowsYouToSpecify,
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          Text(
            AppLocalizations().castsDefaultToTheStartState,
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget appBar() => TopBar(
        showBackButton: false,
        title: AppLocalizations().castAnnouncement,
      );

  Widget fab() {
    return AddButton(
      onPressed: () {
        if (mounted) {
          final DateTime now = DateTime.now();
          setState(
            () {
              schedules.add(
                SlideSchedule(
                  id: now.millisecondsSinceEpoch,
                  slide: Location(
                      id: widget.slide.id,
                      location: widget.slide.id.toString()),
                  stateTimestamp: now.millisecondsSinceEpoch,
                  state: SlideScheduleState(id: 1, stateName: 'Show'),
                ),
              );
            },
          );
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    schedules =
        (widget.slide.schedules ?? []).map((_) => _.copeyWith()).toList();
  }
}
