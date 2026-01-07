class UploadSecurityPolicy {
  String? expiry;
  String? signature;

  UploadSecurityPolicy.fromMap(Map<String, dynamic> map)
      : expiry = map['expiry'],
        signature = map['signature'];
}
