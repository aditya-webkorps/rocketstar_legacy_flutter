import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';

class Schedule {
  final int? id;
  final String? location;
  final String? scheduleName;
  final int? positionNumber;
  final double? createdTimestamp;
  final double? modifiedTimestamp;
  final double? startDate;
  final double? endDate;
  final List<Location>? assignedDevices;
  final List<ScheduledPlaylist>? scheduledPlaylists;
  final Location? workspace;

  Schedule({
    required this.id,
    this.location,
    this.assignedDevices,
    this.endDate,
    this.positionNumber,
    this.scheduledPlaylists,
    this.scheduleName,
    this.startDate,
    this.workspace,
    this.createdTimestamp,
    this.modifiedTimestamp,
  });

  /// Creates Schedule object from given Map object
  Schedule.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        scheduleName = map['scheduleName'],
        positionNumber = map['positionNumber'],
        startDate = map['startDate'],
        endDate = map['endDate'],
        modifiedTimestamp = map['modifiedTimestamp'],
        createdTimestamp = map['createdTimestamp'],
        assignedDevices = List.generate(
          map['assignedDevices'].length,
          (int index) => Location.fromMap(map['assignedDevices'][index]),
        ),
        scheduledPlaylists =
            List.generate(map['scheduledPlaylists'].length, (int index) {
          DateTime _startDate = DateTime.fromMillisecondsSinceEpoch(0);
          DateTime _endDate = DateTime.fromMillisecondsSinceEpoch(0);
          if (map['startDate'] != null) {
            DateTime _scheduleDate =
                DateTime.fromMillisecondsSinceEpoch(map['startDate'].toInt());

            _startDate = DateTime(
              _scheduleDate.year,
              _scheduleDate.month,
              _scheduleDate.day - _scheduleDate.weekday + 1,
            );
          }
          if (map['endDate'] != null) {
            DateTime _scheduleDate =
                DateTime.fromMillisecondsSinceEpoch(map['endDate'].toInt());

            _endDate = DateTime(
              _scheduleDate.year,
              _scheduleDate.month,
              _scheduleDate.day +
                  (DateTime.daysPerWeek - _scheduleDate.weekday),
            );
          }

          return ScheduledPlaylist.fromMap(
            map['scheduledPlaylists'][index],
            // _startDate,
            // _endDate,
          );
        }),
        workspace = Location.fromMap(map['workspace']);

  Schedule copyWith({
    String? location,
    String? scheduleName,
    int? positionNumber,
    double? createdTimestamp,
    double? modifiedTimestamp,
    double? startDate,
    double? endDate,
    List<Location>? assignedDevices,
    List<ScheduledPlaylist>? scheduledPlaylists,
    Location? workspace,
  }) {
    return Schedule(
      id: this.id,
      location: location ?? this.location,
      scheduleName: scheduleName ?? this.scheduleName,
      positionNumber: positionNumber ?? this.positionNumber,
      createdTimestamp: createdTimestamp ?? this.createdTimestamp,
      modifiedTimestamp: modifiedTimestamp ?? this.modifiedTimestamp,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      assignedDevices: assignedDevices ?? this.assignedDevices,
      scheduledPlaylists: scheduledPlaylists ?? this.scheduledPlaylists,
      workspace: workspace ?? this.workspace,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.scheduleName != null) data['scheduleName'] = this.scheduleName;
    if (this.createdTimestamp != null)
      data['createdTimestamp'] = this.createdTimestamp;
    if (this.modifiedTimestamp != null)
      data['modifiedTimestamp'] = this.modifiedTimestamp;
    if (this.positionNumber != null)
      data['positionNumber'] = this.positionNumber;
    if (this.startDate != null) data['startDate'] = this.startDate;
    if (this.endDate != null) data['endDate'] = this.endDate;
    if (this.workspace != null)
      data['workspace'] = {'id': workspace!.id, 'location': workspace!.location};
    return data;
  }
}
