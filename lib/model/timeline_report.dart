import 'dart:ui' show Color;
import 'package:boldcast_v3/base/themes.dart';
import 'package:flutter/material.dart' show Colors;

class TimelineReport {
  int? id;
  String? name;
  Map<int, List<TimelineEvent?>>? timeline;

  TimelineReport.fromMap(Map map) {
    id = map['id'];
    name = map['name'];
    timeline = {};
    if (map['timeline'] is Map) {
      (map['timeline'] as Map).forEach((key, value) {
        int? _day;
        switch (key) {
          case 'monday':
            _day = 0;
            break;
          case 'tuesday':
            _day = 1;
            break;
          case 'wednesday':
            _day = 2;
            break;
          case 'thursday':
            _day = 3;
            break;
          case 'friday':
            _day = 4;
            break;
          case 'saturday':
            _day = 5;
            break;
          case 'sunday':
            _day = 6;
            break;
          default:
        }
        if (_day != null) {
          timeline?[_day] ??= [];
          for (var item in value as List)
            timeline?[_day]?.add(TimelineEvent.fromMap(item));
        }
      });
    }
  }
}

class TimelineEvent {
  Color? color;
  late bool conflict;
  late DateTime start;
  late DateTime end;
  int? id;
  String? name;

  TimelineEvent.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    name = map['name'];
    conflict = map['conflict'];
    color = AppThemes().parseColorFromString(map['color']);
    start =
        DateTime.fromMillisecondsSinceEpoch((map['start'].toInt() ?? 0) * 1000);
    end = DateTime.fromMillisecondsSinceEpoch((map['end'].toInt() ?? 0) * 1000);
  }
}
