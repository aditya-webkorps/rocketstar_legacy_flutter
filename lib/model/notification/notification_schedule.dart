class NotificationSchedule {
  int? id;
  int? publishDay;
  int? publishTimestamp;

  NotificationSchedule({
    this.id,
    this.publishDay,
    this.publishTimestamp,
  });

  /// Creates NotificationSchedule object from given Map object
  NotificationSchedule.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        publishDay = map['publishDay'],
        publishTimestamp = map['publishTimestamp'];

  NotificationSchedule copyWith({
    int? publishDay,
    int? publishTimestamp,
  }) {
    return NotificationSchedule(
      id: this.id,
      publishDay: publishDay ?? this.publishDay,
      publishTimestamp: publishTimestamp ?? this.publishTimestamp,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.publishDay != null) data['publishDay'] = this.publishDay;
    if (this.publishTimestamp != null)
      data['publishTimestamp'] = this.publishTimestamp;
    return data;
  }
}
