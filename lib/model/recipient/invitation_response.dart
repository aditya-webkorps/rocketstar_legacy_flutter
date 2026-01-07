class InvitationResponse {
  String? email;
  bool? success;

  InvitationResponse({
    this.email,
    this.success,
  });

  /// Creates InvitationResponse object from given Map object
  InvitationResponse.fromMap(Map<String, dynamic> map) {
    email = map['email'];
    success = map['success'];
  }

  InvitationResponse copyWith({
    String? email,
    bool? success,
  }) {
    return InvitationResponse(
      success: this.success,
      email: email ?? this.email,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.email != null) data['email'] = this.email;
    if (this.success != null) data['success'] = this.success;
    return data;
  }
}
