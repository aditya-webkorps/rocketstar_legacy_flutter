import 'package:boldcast_v3/model/location.dart';

class NotificationProperty {
  int? id;
  int? propertyId;
  String? propertyValue;
  Location? notification;

  NotificationProperty({
    this.id,
    this.propertyId,
    this.propertyValue,
    this.notification,
  });

  /// Creates NotificationProperty object from given Map object
  NotificationProperty.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    propertyId = map['propertyId'];
    notification = Location.fromMap(map['notification']);
    propertyValue = map['propertyValue'].toString();
  }

  NotificationProperty copyWith({
    int? propertyId,
    String? propertyValue,
    Location? notification,
  }) {
    return NotificationProperty(
      id: this.id,
      propertyId: propertyId ?? this.propertyId,
      propertyValue: propertyValue ?? this.propertyValue,
      notification: notification ?? this.notification,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.propertyId != null) data['propertyId'] = this.propertyId;
    if (this.propertyValue != null) data['propertyValue'] = this.propertyValue;
    return data;
  }
}
