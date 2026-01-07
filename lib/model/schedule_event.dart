import 'dart:ui';

import 'package:flutter/material.dart';

class ScheduleEvent {
  Map<String, dynamic>? schedule;
  int? startDate;
  int? endDate;
  String? playlistName;
  int? id;
  Color? color;
  num? playlistId;
  bool? overlapped;
  List<ScheduleEvent>? overlappedEvents;
  num? modifiedTimestamp;

  ScheduleEvent({
    this.color,
    this.id,
    this.endDate,
    this.playlistName,
    this.modifiedTimestamp,
    this.overlapped,
    this.overlappedEvents,
    this.playlistId,
    this.schedule,
    this.startDate,
  });

  ScheduleEvent.fromMap(data) {
    // Playlist default color.
    Color? _playlistColor = Colors.grey;

    // Try to get playlist color.
    if (data['color'].runtimeType == String) {
      try {
        String hexString = data['color'].replaceFirst('#', '0xff');
        _playlistColor = Color(int.parse(hexString));
      } catch (e) {}
    } else if (data['color'].runtimeType == Color) {
      _playlistColor = data['color'];
    }

    this.startDate = data['startDate'] ?? 0;
    this.endDate = data['endDate'] ?? 0;
    this.playlistName = data['playlistName'] ?? '';
    this.id = data['id'] ?? 0;
    this.color = _playlistColor;
    this.playlistId = data['playlistId'] ?? 0;
    this.overlapped =  data['overlapped'] ?? false;
    this.overlappedEvents = data['overlappedEvents'];
    this.schedule = data['schedule'] ?? {};
    this.modifiedTimestamp = data['modifiedTimestamp'] ?? 0;
  }
}
