import 'package:boldcast_v3/model/location.dart';

class AccountInvitation {
  int? id;
  String? location;
  String? email;
  bool? isAccepted;
  Location account;
  Location inviter;

  /// Creates AccountInvitation object from given Map object
  AccountInvitation.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        email = map['email'],
        isAccepted = map['isAccepted'],
        account = Location.fromMap(map['account']),
        inviter = Location.fromMap(map['inviter']);
}
