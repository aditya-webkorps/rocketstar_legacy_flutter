import 'package:boldcast_v3/model/device_type.dart';
import 'package:boldcast_v3/model/location.dart';
import 'device_status.dart';
import 'device_orientation.dart';

class Device {
  int? id;
  String? location;
  String? deviceName;
  String? ipv4;
  String? ipv6;
  bool? isDisconnected;
  bool? isVirtual;
  bool? notificationsEnabled;
  bool? isLocked;
  String? model;
  double? macAddress;
  String? secretCode;
  String? timezoneKey;
  double? lastCheckinTimestamp;
  double? createdTimestamp;
  double? modifiedTimestamp;
  int? positionNumber;
  Location? playlist;
  DeviceOrientation? deviceOrientation;
  DeviceStatus? deviceStatus;
  DeviceType? deviceType;
  Location? deviceGroup;
  List<Location>? assignedSchedules;
  List? sources;
  List<double>? latlng;

  /// Default Device constructor.
  Device({
    this.id,
    this.location,
    this.deviceName,
    this.ipv4,
    this.ipv6,
    this.isDisconnected,
    this.notificationsEnabled,
    this.model,
    this.isLocked,
    this.macAddress,
    this.deviceOrientation,
    this.secretCode,
    this.timezoneKey,
    this.lastCheckinTimestamp,
    this.createdTimestamp,
    this.modifiedTimestamp,
    this.positionNumber,
    this.playlist,
    this.deviceStatus,
    this.deviceGroup,
    this.assignedSchedules,
    this.isVirtual,
    this.sources,
    this.deviceType,
    this.latlng,
  });

  /// Creates Device object from given Map object
  Device.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    location = map['location'];
    deviceName = map['deviceName'];
    ipv4 = map['ipv4'];
    ipv6 = map['ipv6'];
    isDisconnected = map['isDisconnected'];
    notificationsEnabled = map['notificationsEnabled'];
    model = map['model'];
    macAddress = map['macAddress'];
    isLocked = map['isLocked'] ?? false;
    deviceOrientation = map['deviceOrientation'] != null
        ? DeviceOrientation.fromMap(map['deviceOrientation'])
        : null;
    deviceType = map['deviceType'] != null
        ? DeviceType.fromMap(map['deviceType'])
        : null;
    secretCode = map['secretCode'];
    timezoneKey = map['timezoneKey'];
    lastCheckinTimestamp = map['lastCheckinTimestamp'];
    createdTimestamp = map['createdTimestamp'];
    modifiedTimestamp = map['modifiedTimestamp'];
    positionNumber = map['positionNumber'];
    playlist =
        map['playlist'] != null ? Location.fromMap(map['playlist']) : null;
    deviceStatus = DeviceStatus.fromMap(map['deviceStatus']);
    deviceGroup = map['deviceGroup'] != null
        ? Location.fromMap(map['deviceGroup'])
        : null;
    isVirtual = map['isVirtual'];
    latlng = [];
    if (map['latlng'] is List) {
      for (var item in map['latlng']) {
        num? _coordinate;
        if (item is num) {
          _coordinate = item;
        } else if (item is String) {
          _coordinate = double.tryParse(item);
        }
        if (_coordinate != null) latlng?.add(_coordinate.toDouble());
      }
    }

    // map['latlng'] != null ? map['latlng'] : [];
    sources = [];
    if (map['sources'] != null) sources = map['sources'];
    assignedSchedules = (map['assignedSchedules'] as List?)?.map((schedule) {
      return Location.fromMap(schedule);
    }).toList();
  }

  /// Converts the Device object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.deviceName != null) data['deviceName'] = this.deviceName;
    if (this.ipv4 != null) data['ipv4'] = this.ipv4;
    if (this.ipv6 != null) data['ipv6'] = this.ipv6;
    if (this.isVirtual != null) data['isVirtual'] = this.isVirtual;
    if (this.isLocked != null) data['isLocked'] = this.isLocked;
    if (this.isDisconnected != null)
      data['isDisconnected'] = this.isDisconnected;
    if (this.notificationsEnabled != null)
      data['notificationsEnabled'] = this.notificationsEnabled;
    if (this.model != null) data['model'] = this.model;
    if (this.macAddress != null) data['macAddress'] = this.macAddress;
    if (this.deviceOrientation != null)
      data['deviceOrientation'] = this.deviceOrientation!.toMap();
    if (this.secretCode != null) data['secretCode'] = this.secretCode;
    if (this.timezoneKey != null) data['timezoneKey'] = this.timezoneKey;
    if (this.lastCheckinTimestamp != null)
      data['lastCheckinTimestamp'] = this.lastCheckinTimestamp;
    if (this.createdTimestamp != null)
      data['createdTimestamp'] = this.createdTimestamp;
    if (this.modifiedTimestamp != null)
      data['modifiedTimestamp'] = this.modifiedTimestamp;
    if (this.positionNumber != null)
      data['positionNumber'] = this.positionNumber;
    if (this.playlist != null) data['playlist'] = this.playlist;
    if (this.deviceStatus != null)
      data['deviceStatus'] = this.deviceStatus!.toMap();
    if (this.deviceGroup != null) data['deviceGroup'] = this.deviceGroup;
    if (this.assignedSchedules != null)
      data['assignedSchedules'] = this.assignedSchedules;
    return data;
  }

  Device copyWith({
    int? id,
    String? location,
    String? deviceName,
    String? ipv4,
    String? ipv6,
    bool? isDisconnected,
    bool? isVirtual,
    bool? notificationsEnabled,
    bool? isLocked,
    String? model,
    String? macAddress,
    DeviceOrientation? deviceOrientation,
    String? secretCode,
    String? timezoneKey,
    String? lastCheckinTimestamp,
    String? createdTimestamp,
    String? modifiedTimestamp,
    int? positionNumber,
    Location? playlist,
    DeviceStatus? deviceStatus,
    Location? deviceGroup,
    List<Location>? assignedSchedules,
    List? sources,
  }) {
    return Device(
      id: id ?? this.id,
      location: location ?? this.location,
      deviceName: deviceName ?? this.deviceName,
      ipv4: ipv4 ?? this.ipv4,
      ipv6: ipv6 ?? this.ipv6,
      isLocked: isLocked ?? this.isLocked,
      isDisconnected: isDisconnected ?? this.isDisconnected,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      model: model ?? this.model,
      isVirtual: isVirtual ?? this.isVirtual,
      macAddress: macAddress as double? ?? this.macAddress,
      deviceOrientation: deviceOrientation ?? this.deviceOrientation,
      secretCode: secretCode ?? this.secretCode,
      timezoneKey: timezoneKey ?? this.timezoneKey,
      lastCheckinTimestamp:
          lastCheckinTimestamp as double? ?? this.lastCheckinTimestamp,
      createdTimestamp: createdTimestamp as double? ?? this.createdTimestamp,
      modifiedTimestamp: modifiedTimestamp as double? ?? this.modifiedTimestamp,
      positionNumber: positionNumber ?? this.positionNumber,
      playlist: playlist ?? this.playlist,
      deviceStatus: deviceStatus ?? this.deviceStatus,
      deviceGroup: deviceGroup ?? this.deviceGroup,
      assignedSchedules: assignedSchedules ?? this.assignedSchedules,
      sources: sources ?? this.sources,
    );
  }

  Location getLocation() {
    return Location(id: this.id, location: this.location);
  }
}
