import 'package:boldcast_v3/model/location.dart';

class Account {
  num? id;
  String? location;
  String? accountName;
  bool? isActive;
  bool? isTrial;
  num? trialEndTimestamp;
  String? company;
  String? industry;
  List<Location> users;
  List<Location> workspaces;
  List<Location> groups;
  List<Location> invitations;
  Location? billingInfo;

  /// Creates Device object from given Map object
  Account.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        accountName = map['accountName'],
        isActive = map['isActive'],
        isTrial = map['isTrial'],
        trialEndTimestamp = map['trialEndTimestamp'],
        company = map['company'],
        industry = map['industry'],
        users = (map['users'] as List)
            .map((user) => Location.fromMap(user))
            .toList(),
        workspaces = (map['workspaces'] as List)
            .map((workspace) => Location.fromMap(workspace))
            .toList(),
        groups = (map['groups'] as List)
            .map((group) => Location.fromMap(group))
            .toList(),
        billingInfo = map['billingInfo'] != null
            ? Location.fromMap(map['billingInfo'])
            : null,
        invitations = (map['invitations'] as List)
            .map((invitation) => Location.fromMap(invitation))
            .toList();
}
