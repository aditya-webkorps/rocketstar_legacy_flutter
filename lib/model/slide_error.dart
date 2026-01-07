class SlideError {
  /// Service error code.
  int? id;

  /// Associated human-readable error createdTimestamp.
  num? createdTimestamp;

  /// Optional message providing more information on the error.
  String? message;

  /// Default SlideError constructor.
  SlideError({this.id, this.createdTimestamp, this.message});

  /// Creates SlideError object from given Map object
  SlideError.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    createdTimestamp = map['createdTimestamp'] ?? 0;
    message = map['message'];
  }

  /// Converts the SlideError object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['createdTimestamp'] = this.createdTimestamp;
    data['message'] = this.message;
    return data;
  }
}
