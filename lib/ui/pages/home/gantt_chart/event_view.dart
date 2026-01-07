import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/timeline_report.dart';
import 'package:boldcast_v3/ui/pages/home/gantt_chart/gantt_chart_styles.dart';
import 'package:flutter/material.dart';

class ScheduledEventView extends StatelessWidget {
  final double height;
  final double width;
  final double top;
  final double left;
  final TimelineEvent event;

  const ScheduledEventView({
    Key? key,
    required this.event,
    required this.height,
    required this.width,
    required this.top,
    required this.left,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final GanttChartStyles _styles = GanttChartStyles();
    return Positioned(
      top: top,
      left: left,
      child: Container(
        height: (height - 2).isNegative ? 0 : height - 2,
        width: (width - 2).isNegative ? 0 : width - 2,
        decoration: BoxDecoration(
          borderRadius: _styles.sceheduledPlaylistBorderRadius,
          color: event.conflict ? Theme.of(context).colorScheme.error : event.color,
        ),
        child: !event.conflict
            ? Padding(
                padding: _styles.sceheduledPlaylistPaddingLeft,
                child: Text(
                  event.name ?? '',
                  style: Theme.of(context).primaryTextTheme.titleSmall?.copyWith(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                      ),
                ),
              )
            : Center(
                child: Icon(
                  Icons.report_problem,
                  color: Theme.of(
                          AppKeys.navigatorKey.currentState!.overlay!.context)
                      .scaffoldBackgroundColor,
                ),
              ),
      ),
    );
  }
}
