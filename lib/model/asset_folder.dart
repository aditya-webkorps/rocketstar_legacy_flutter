import 'package:boldcast_v3/model/location.dart';

class AssetFolder {
  int? id;
  String? location;
  String? folderName;
  double? createdTimestamp;
  Location? parentFolder;
  List<Location> nodes;
  List<Location> assets;

  AssetFolder.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        folderName = map['folderName'],
        createdTimestamp = map['createdTimestamp'],
        parentFolder = map['parentFolder'] != null
            ? Location.fromMap(map['parentFolder'])
            : null,
        nodes = (map['nodes'] as List)
            .map((user) => Location.fromMap(user))
            .toList(),
        assets = (map['assets'] as List)
            .map((workspace) => Location.fromMap(workspace))
            .toList();
}
