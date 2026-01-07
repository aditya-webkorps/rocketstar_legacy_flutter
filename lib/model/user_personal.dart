import 'location.dart';

class UserPersonal {
  int? id;
  String? location;
  String? email;
  String? firstName;
  String? lastName;
  String? phoneNumber;
  bool? isEmailEnabled;
  bool? isPhoneEnabled;
  String? picture;
  List<Location>? accounts;
  List<Location>? requests;
  List<Location>? workspaces;
  List? integrations;

  UserPersonal({
    required this.firstName,
    required this.lastName,
    required this.isEmailEnabled,
    required this.isPhoneEnabled,
    required this.phoneNumber,
    this.accounts,
    this.email,
    this.id,
    this.integrations,
    this.location,
    this.picture,
    this.requests,
    this.workspaces,
  });

  /// Creates UserPersonal object from given Map object
  UserPersonal.fromMap(Map map)
      : id = map['id'],
        location = map['location'],
        email = map['email'],
        firstName = map['firstName'],
        lastName = map['lastName'],
        phoneNumber = map['phoneNumber'],
        picture = map['picture'],
        isEmailEnabled = map['isEmailEnabled'] ?? true,
        isPhoneEnabled = map['isPhoneEnabled'] ?? false,
        accounts = (map['accounts'] as List?)
                ?.map((location) => Location.fromMap(location))
                .toList() ??
            [],
        requests = (map['requests'] as List?)
                ?.map((location) => Location.fromMap(location))
                .toList() ??
            [],
        workspaces = (map['workspaces'] as List?)
                ?.map((location) => Location.fromMap(location))
                .toList() ??
            [],
        integrations = (map['integrations'] as List?);
}
