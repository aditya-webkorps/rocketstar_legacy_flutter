import 'package:boldcast_v3/model/location.dart';

class DeviceGroup {
  int? id;
  String? location;
  String? groupName;
  int? positionNumber;
  List<Location?> devices;
  double? createdTimestamp;
  double? modifiedTimestamp;
  Location? workspace;

  DeviceGroup({
    required this.id,
    this.location,
    this.devices = const [],
    this.createdTimestamp,
    this.groupName,
    this.modifiedTimestamp,
    this.positionNumber,
    this.workspace,
  });

  /// Creates DeviceGroup object from given Map object
  DeviceGroup.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        groupName = map['groupName'],
        positionNumber = map['positionNumber'],
        devices = (map['devices'] as List)
            .map((device) => Location.fromMap(device))
            .toList(),
        createdTimestamp = map['createdTimestamp'],
        modifiedTimestamp = map['modifiedTimestamp'],
        workspace = map['workspace'] != null
            ? Location.fromMap(map['workspace'])
            : null;

  /// Converts the DeviceGroup object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.groupName != null) data['groupName'] = this.groupName;
    if (this.positionNumber != null)
      data['positionNumber'] = this.positionNumber;
    if (this.createdTimestamp != null)
      data['createdTimestamp'] = this.createdTimestamp;
    if (this.modifiedTimestamp != null)
      data['modifiedTimestamp'] = this.modifiedTimestamp;
    if (this.workspace != null) data['workspace'] = this.workspace;
    return data;
  }

  Location getLocation() {
    return Location(id: this.id, location: this.location);
  }
}
