class NotificationDisplayType {
  int? id;
  String? typeName;

  NotificationDisplayType({
    this.id,
    this.typeName,
  });

  /// Creates NotificationDisplayType object from given Map object
  NotificationDisplayType.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        typeName = map['typeName'];

  NotificationDisplayType copyWith({
    String? typeName,
  }) {
    return NotificationDisplayType(
      id: this.id,
      typeName: typeName ?? this.typeName,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.typeName != null) data['typeName'] = this.typeName;

    return data;
  }
}
