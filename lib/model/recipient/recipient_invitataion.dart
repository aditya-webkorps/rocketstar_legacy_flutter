import 'package:boldcast_v3/model/location.dart';

class RecipientInvitation {
  int? id;
  String? email;
  bool? isAccepted;
  Location? inviter;
  Map? workspace;

  RecipientInvitation({
    this.id,
    this.email,
    this.workspace,
    this.inviter,
    this.isAccepted,
  });

  /// Creates RecipientInvitation object from given Map object
  RecipientInvitation.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    email = map['email'];
    workspace = map['workspace'];
    inviter = Location.fromMap(map['inviter']);
    isAccepted = map['isAccepted'];
  }

  RecipientInvitation copyWith({
    Location? inviter,
    Map? workspace,
    String? email,
    bool? isAccepted,
  }) {
    return RecipientInvitation(
      id: this.id,
      inviter: inviter ?? this.inviter,
      workspace: workspace ?? this.workspace,
      email: email ?? this.email,
      isAccepted: isAccepted ?? this.isAccepted,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.email != null) data['email'] = this.email;
    if (this.inviter != null) data['inviter'] = this.inviter!.toMap();
    if (this.workspace != null) data['workspace'] = this.workspace;
    if (this.isAccepted != null) data['isAccepted'] = this.isAccepted;
    return data;
  }
}
