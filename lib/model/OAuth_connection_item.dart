import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/model/integration_type.dart';

class OAuthConnectionItem {
  int? id;
  String? name;
  String? type;
  String? revokeUrl;
  IntegrationType? integrationType;

  /// Creates OAuthConnection object from given Map object
  OAuthConnectionItem.fromMap(Map map) {
    this.id = map['id'];
    this.name = map['name'];
    this.type = map['type'];
    this.integrationType =
        IntegrationType.fromMap(map['integrationType'] ?? {});
    this.revokeUrl = '${BoldcastUrls().oauth}$type/$id${BoldcastUrls().revoke}';
  }
}
