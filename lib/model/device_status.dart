class DeviceStatus {
  int? id;
  String? location;
  String? statusName;


  DeviceStatus({required this.id, this.location, this.statusName});

  /// Creates DeviceStatus object from given Map object
  DeviceStatus.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        statusName = map['statusName'];

  /// Converts the DeviceStatus object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.statusName != null) data['statusName'] = this.statusName;
    return data;
  }
}
