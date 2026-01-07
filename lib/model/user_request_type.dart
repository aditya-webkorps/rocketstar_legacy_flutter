class UserRequestType {
  int? id;
  String? location;
  String? typeName;

   /// Creates UserRequestType object from given Map object
  UserRequestType.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        typeName = map['typeName'];
}
