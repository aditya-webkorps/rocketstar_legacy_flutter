class UserBasic {
  int? id;
  String? location;
  String? email;
  String? firstName;
  String? lastName;
  String? picture;

  /// Creates UserBasic object from given Map object
  UserBasic.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        email = map['email'],
        firstName = map['firstName'],
        lastName = map['lastName'],
        picture = map['picture'];
}
