class UserFavorite<T> {
  int? userId;
  String? resourceType;
  int? resourceId;
  String? location;
  T? resource;

  /// Creates UserFavorite object from given Map object.
  UserFavorite.fromMap(Map<String, dynamic> map)
      : userId = map['userId'],
        resourceType = map['resourceType'],
        resourceId = map['resourceId'],
        resource = map['resource'],
        location = map['location'];
}
