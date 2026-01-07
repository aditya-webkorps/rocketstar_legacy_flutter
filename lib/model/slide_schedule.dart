import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/slide_schedule_state.dart';

class SlideSchedule {
  int? id;
  int? stateTimestamp;
  Location? slide;
  SlideScheduleState? state;

  /// Default SlideSchedule constructor.
  SlideSchedule({
    this.id,
    this.slide,
    this.state,
    this.stateTimestamp,
  });

  /// Creates SlideSchedule object from given Map object
  SlideSchedule.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    stateTimestamp = (map['stateTimestamp'] as num).toInt();
    slide = Location.fromMap(map['slide']);
    state = SlideScheduleState.fromMap(map['state']);
  }

  SlideSchedule copeyWith({
    int? stateTimestamp,
    Location? slide,
    SlideScheduleState? state,
  }) {
    return SlideSchedule(
      id: this.id,
      stateTimestamp: stateTimestamp ?? this.stateTimestamp,
      state: state ?? this.state!?.copyWith(),
    );
  }

  /// Converts the SlideSchedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['stateTimestamp'] = this.stateTimestamp;
    data['slide'] = this.slide?.toMap();
    data['state'] = this.state?.toMap();
    return data;
  }
}
