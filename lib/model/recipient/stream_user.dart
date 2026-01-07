class StreamUser {
  int? id;
  String? email;
  String? firstName;
  String? lastName;
  String? picture;

  StreamUser({
    this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.picture,
  });

  /// Creates StreamUser object from given Map object
  StreamUser.fromMap(Map<String, dynamic>? map) {
    if (map == null) return;
    id = map['id'];
    email = map['email'];
    firstName = map['firstName'];
    lastName = map['lastName'];
    picture = map['picture'];
  }

  StreamUser copyWith({
    String? email,
    String? firstName,
    String? lastName,
    String? picture,
  }) {
    return StreamUser(
      id: this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      picture: picture ?? this.picture,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.email != null) data['email'] = this.email;
    if (this.firstName != null) data['firstName'] = this.firstName;
    if (this.lastName != null) data['lastName'] = this.lastName;
    if (this.picture != null) data['picture'] = this.picture;
    return data;
  }
}
