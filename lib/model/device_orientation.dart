class DeviceOrientation {
  int? id;
  String? location;
  String? orientationName;

  DeviceOrientation({required this.id, this.location, this.orientationName});

  /// Creates DeviceOrientation object from given Map object
  DeviceOrientation.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        orientationName = map['orientationName'];

  /// Converts the DeviceOrientation object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.orientationName != null)
      data['orientationName'] = this.orientationName;
    return data;
  }
}
