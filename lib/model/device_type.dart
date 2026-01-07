class DeviceType {
  int? id;
  String? typeName;

  DeviceType({
    required this.id,
    this.typeName,
  });

  /// Creates DeviceType object from given Map object
  DeviceType.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        typeName = map['typeName'];

  /// Converts the DeviceType object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.typeName != null) data['typeName'] = this.typeName;
    return data;
  }
}
