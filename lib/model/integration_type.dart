import 'package:cached_network_image/cached_network_image.dart';

class IntegrationType {
  String? description;
  String? form;
  String? type;
  List? fields;
  int? id;
  String? name;
  String? icon;
  String? loginButton;
  CachedNetworkImage? image;

  IntegrationType({
    this.description,
    this.fields,
    this.form,
    this.id,
    this.name,
    this.type,
    this.icon,
    this.image,
  });

  IntegrationType.fromMap(Map<String, dynamic> map) {
    description = map["description"];
    fields = map["fields"] ?? [];
    type = map["type"];
    icon = map["icon"];
    form = map["form"];
    id = map["id"];
    name = map["name"];
    loginButton = map["loginButton"];
    image = CachedNetworkImage(imageUrl: icon ?? '', width: 25);
  }
}
