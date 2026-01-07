class IntegrationFolder {
  String? id;
  String? name;
  String? mimeType;
  num? modifiedTime;

  /// Creates InputField object from given Map object
  IntegrationFolder.fromMap(Map<String, dynamic> map){
    id = "${map['id']}";
    name = map['name'];
    mimeType = map['mimeType'];
    modifiedTime = map['modifiedTime'];
  }
}
