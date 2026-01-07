class UserBasicWithGroup {
  int? id;
  String? location;
  String? email;
  String? picture;
  Map<String, dynamic> group;

  /// Creates UserBasicWithGroup object from given Map object
  UserBasicWithGroup.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        email = map['email'],
        picture = map['picture'],
        group = {
          'id': map['group']['id'],
          'location': map['group']['location'],
        };
}
