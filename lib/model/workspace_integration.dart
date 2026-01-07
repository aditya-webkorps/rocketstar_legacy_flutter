import 'package:boldcast_v3/model/integration_type.dart';

class WorkspaceIntegration {
  int? id;
  String? name;
  String? type;
  bool? isExpired;
  String? revokeUrl;
  String? url;
  IntegrationType? integrationType;

  WorkspaceIntegration({
    this.name,
    this.revokeUrl,
    this.url,
    this.type,
    this.integrationType,
  });

  WorkspaceIntegration.fromMap(Map<String, dynamic> map) {
    id = map["id"];
    name = map["name"];
    type = map["type"];
    isExpired = map["isExpired"];
    this.integrationType =
        IntegrationType.fromMap(map['integrationType'] ?? {});
  }
}
