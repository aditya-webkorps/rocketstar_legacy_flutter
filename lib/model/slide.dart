import 'package:boldcast_v3/model/slide_error.dart';
import 'package:boldcast_v3/model/slide_schedule.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';

class Slide {
  int? id;
  String? location;
  String? slideName;
  int? positionNumber;
  int? durationInSeconds;
  int? transition;
  Map? properties;
  SlideTypeFull? slideType;
  double? createdTimestamp;
  double? modifiedTimestamp;
  double? disabledTimestamp;
  double? enabledTimestamp;
  Map? parentPlaylist;
  List? tags;
  List<SlideError>? errors;
  List<SlideSchedule>? schedules;

  Slide({
    this.id,
    this.enabledTimestamp,
    this.transition,
    this.createdTimestamp,
    this.disabledTimestamp,
    this.modifiedTimestamp,
    this.schedules,
    this.durationInSeconds,
    this.slideName,
    this.slideType,
    this.location,
    this.errors,
    this.tags,
    this.parentPlaylist,
    this.positionNumber,
    this.properties,
  });

  /// Creates Slide object from given Map object
  Slide.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    location = map['location'];
    slideName = map['slideName'];
    positionNumber = map['positionNumber'];
    durationInSeconds = map['durationInSeconds'];
    transition = map['transition'];
    tags = map['tags'];
    createdTimestamp = map['createdTimestamp'];
    modifiedTimestamp = map['modifiedTimestamp'];
    disabledTimestamp = map['disabledTimestamp'];
    enabledTimestamp = map['enabledTimestamp'];
    parentPlaylist = map['parentPlaylist'];
    properties = map['properties'];
    if (map['slideType'] is Map) {
      slideType = SlideTypeFull.fromMap(map['slideType']);
    }
    errors = [];
    if (map['errors'] is List) {
      for (var item in map['errors']) {
        errors!.add(SlideError.fromMap(item));
      }
    }
    schedules = [];
    if (map['schedules'] is List) {
      for (var item in map['schedules']) {
        schedules!.add(SlideSchedule.fromMap(item));
      }
    }
  }

  Slide copyWith({
    String? location,
    String? slideName,
    int? positionNumber,
    int? durationInSeconds,
    int? transition,
    Map? properties,
    SlideTypeFull? slideType,
    double? createdTimestamp,
    double? modifiedTimestamp,
    double? disabledTimestamp,
    double? enabledTimestamp,
    Map? parentPlaylist,
    List? tags,
    List<SlideError>? errors,
    List<SlideSchedule>? schedules,
  }) {
    return Slide(
      id: this.id,
      location: location ?? this.location,
      slideName: slideName ?? this.slideName,
      positionNumber: positionNumber ?? this.positionNumber,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      transition: transition ?? this.transition,
      properties: Map.from(properties ?? this.properties!),
      parentPlaylist: Map.from(parentPlaylist ?? this.parentPlaylist!),
      slideType: slideType ?? this.slideType,
      createdTimestamp: createdTimestamp ?? this.createdTimestamp,
      disabledTimestamp: disabledTimestamp ?? this.disabledTimestamp,
      enabledTimestamp: enabledTimestamp ?? this.enabledTimestamp,
      modifiedTimestamp: modifiedTimestamp ?? this.modifiedTimestamp,
      tags: List.from(tags ?? this.tags!),
      errors: List.from(errors ?? this.errors!),
      schedules: List.from(schedules ?? this.schedules!),
    );
  }
}
