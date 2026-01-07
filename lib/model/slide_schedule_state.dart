class SlideScheduleState {
  int? id;
  String? stateName;

  /// Default SlideScheduleState constructor.
  SlideScheduleState({
    this.id,
    this.stateName,
  });

  /// Creates SlideScheduleState object from given Map object
  SlideScheduleState.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    stateName = map['stateName'];
  }

  /// Converts the SlideScheduleState object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['stateName'] = this.stateName;
    return data;
  }

  SlideScheduleState copyWith({String? stateName}) {
    return SlideScheduleState(
      id: this.id,
      stateName: stateName ?? this.stateName,
    );
  }
}
