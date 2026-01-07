import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:flutter/material.dart';

class ScheduledPlaylist {
  int? id;
  Location? playlist;
  bool? onMonday;
  bool? onTuesday;
  bool? onWednesday;
  bool? onThursday;
  bool? onFriday;
  bool? onSaturday;
  bool? onSunday;
  int? endSeconds;
  int? startSeconds;
  Location? schedule;
  Color? color;
  String? colorCode;

  ScheduledPlaylist({
    this.id,
    this.playlist,
    this.endSeconds = 0,
    this.schedule,
    this.startSeconds = 0,
    this.onFriday = false,
    this.onMonday = false,
    this.onTuesday = false,
    this.onSaturday = false,
    this.onSunday = false,
    this.onThursday = false,
    this.onWednesday = false,
  });

  /// Creates ScheduledPlaylist object from given Map object
  ScheduledPlaylist.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    onFriday = map['onFriday'] ?? false;
    onMonday = map['onMonday'] ?? false;
    onTuesday = map['onTuesday'] ?? false;
    onSaturday = map['onSaturday'] ?? false;
    onSunday = map['onSunday'] ?? false;
    onThursday = map['onThursday'] ?? false;
    onWednesday = map['onWednesday'] ?? false;
    startSeconds = map['startSeconds'] ?? 0;
    endSeconds = map['endSeconds'] ?? 0;
    playlist = Location.fromMap(map['playlist']);
    schedule = Location.fromMap(map['schedule']);
    color = AppThemes().parseColorFromString(map['color']);
    colorCode = map['color'] ?? '0xff000000';
  }

  /// Converts the ScheduledPlaylist object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.onFriday != null) data['onFriday'] = this.onFriday;
    if (this.onMonday != null) data['onMonday'] = this.onMonday;
    if (this.onTuesday != null) data['onTuesday'] = this.onTuesday;
    if (this.onSaturday != null) data['onSaturday'] = this.onSaturday;
    if (this.onSunday != null) data['onSunday'] = this.onSunday;
    if (this.onThursday != null) data['onThursday'] = this.onThursday;
    if (this.onWednesday != null) data['onWednesday'] = this.onWednesday;
    if (this.endSeconds != null) data['endSeconds'] = this.endSeconds;
    if (this.startSeconds != null) data['startSeconds'] = this.startSeconds;
    if (this.playlist != null)
      data['playlist'] = {'id': playlist!.id, 'location': playlist!.location};
    if (this.schedule != null)
      data['schedule'] = {'id': schedule!.id, 'location': schedule!.location};
    return data;
  }

  ScheduledPlaylist copyWith({
    int? id,
    Location? playlist,
    bool? onMonday,
    bool? onTuesday,
    bool? onWednesday,
    bool? onThursday,
    bool? onFriday,
    bool? onSaturday,
    bool? onSunday,
    int? endSeconds,
    int? startSeconds,
    Location? schedule,
  }) {
    return ScheduledPlaylist(
      id: id ?? this.id,
      playlist: playlist ?? this.playlist,
      onMonday: onMonday ?? this.onMonday,
      onTuesday: onTuesday ?? this.onTuesday,
      onWednesday: onWednesday ?? this.onWednesday,
      onThursday: onThursday ?? this.onThursday,
      onFriday: onFriday ?? this.onFriday,
      onSaturday: onSaturday ?? this.onSaturday,
      onSunday: onSunday ?? this.onSunday,
      endSeconds: endSeconds ?? this.endSeconds,
      startSeconds: startSeconds ?? this.startSeconds,
      schedule: schedule ?? this.schedule,
    );
  }
}
