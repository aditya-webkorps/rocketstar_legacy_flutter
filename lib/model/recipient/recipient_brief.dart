import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/recipient/stream_user.dart';

class RecipientBrief {
  int? id;
  num? lastCheckinTimestamp;
  bool? registered;
  List<Location>? recipientGroups;
  StreamUser? streamUser;

  RecipientBrief({
    this.id,
    this.lastCheckinTimestamp,
    this.streamUser,
    this.recipientGroups,
    this.registered,
  });

  /// Creates RecipientBrief object from given Map object
  RecipientBrief.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        lastCheckinTimestamp = map['lastCheckinTimestamp'],
        streamUser = StreamUser.fromMap(map['streamUser']),
        recipientGroups = (map['recipientGroups'] as List?)
            ?.map((group) => Location.fromMap(group))
            .toList(),
        registered = map['registered'];

  RecipientBrief copyWith({
    StreamUser? streamUser,
    List<Location>? recipientGroups,
    int? lastCheckinTimestamp,
    bool? registered,
  }) {
    return RecipientBrief(
      id: this.id,
      recipientGroups: recipientGroups ?? this.recipientGroups,
      streamUser: streamUser ?? this.streamUser,
      lastCheckinTimestamp: lastCheckinTimestamp ?? this.lastCheckinTimestamp,
      registered: registered ?? this.registered,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.lastCheckinTimestamp != null)
      data['lastCheckinTimestamp'] = this.lastCheckinTimestamp;
    if (this.recipientGroups != null)
      data['recipientGroups'] = this.recipientGroups;
    if (this.streamUser != null) data['streamUser'] = this.streamUser;
    if (this.registered != null) data['registered'] = this.registered;
    return data;
  }
}
