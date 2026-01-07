class Location {
  num? id;
  String? location;

  Location({required this.id, required this.location});

  /// Creates Device object from given Map object
  Location.fromMap(Map<String, dynamic> map) {
    id = map.containsKey('id') ? map['id'] : null;
    location = map.containsKey('location') ? map['location'] : null;
  }

  /// Converts the Location object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    return data;
  }
}
