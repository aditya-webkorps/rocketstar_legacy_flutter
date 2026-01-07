import 'package:boldcast_v3/model/user_basic.dart';
import 'package:boldcast_v3/model/user_request_type.dart';

class UserRequest {
  int? id;
  String? location;
  String? summary;
  double? createdTimestamp;
  UserBasic? user;
  UserRequestType? type;

  UserRequest(
      {this.id,
      this.location,
      this.user,
      this.createdTimestamp,
      this.summary,
      this.type});

  /// Creates UserRequest object from given Map object
  UserRequest.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        summary = map['summary'],
        createdTimestamp = map['createdTimestamp'],
        user = UserBasic.fromMap(map['user']),
        type = UserRequestType.fromMap(map['type']);
}
