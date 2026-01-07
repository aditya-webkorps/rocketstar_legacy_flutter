///  Cloud API Error object.
class CloudError {
  /// Service error code.
  final String? code;

  /// Associated human-readable error label.
  final String? label;

  /// Optional message providing more information on the error.
  final String? message;

  /// Default CloudError constructor.
  CloudError({this.code, this.label, this.message});

  /// Creates CloudError object from given Map object
  CloudError.fromMap(Map<String, dynamic> json)
      : code = json['code'],
        label = json['label'],
        message = json['message'];

  /// Converts the CloudError object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['label'] = this.label;
    data['message'] = this.message;
    return data;
  }
}
