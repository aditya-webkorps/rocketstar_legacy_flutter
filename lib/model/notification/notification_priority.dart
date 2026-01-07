class NotificationPriority {
  int? id;
  String? priorityName;

  NotificationPriority({
    this.id,
    this.priorityName,
  });

  /// Creates NotificationPriority object from given Map object
  NotificationPriority.fromMap(Map<String, dynamic>? map) {
    if (map != null) {
      id = map.containsKey('id') ? map['id'] : null;
      priorityName =
          map.containsKey('priorityName') ? map['priorityName'] : null;
    }
  }

  NotificationPriority copyWith({
    String? priorityName,
  }) {
    return NotificationPriority(
      id: this.id,
      priorityName: priorityName ?? this.priorityName,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.priorityName != null) data['priorityName'] = this.priorityName;
    return data;
  }
}
