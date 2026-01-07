class UserInvitation {
  int? id;
  String? location;
  String? email;
  bool isAccepted;
  String? accountName;
  String? registrationCode;

  UserInvitation({
    required this.id,
    required this.email,
    required this.isAccepted,
    this.location,
    this.accountName,
    this.registrationCode
  });

  UserInvitation.fromMap(Map map)
    : id = map['id'],
      location = map['location'],
      email = map['location'],
      isAccepted = map['isAccepted'] ?? false,
      accountName = map['accountName'],
      registrationCode = map['registrationCode'];

}