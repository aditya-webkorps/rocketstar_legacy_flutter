class OAuthResource {
  String? id;
  String? name;

  /// Creates OAuthConnection object from given Map object
  OAuthResource.fromMap(Map<String, dynamic> map)
      : id = map['id'].toString(),
        name = map['name'];
}
