import 'package:boldcast_v3/model/location.dart';

class AssetFile {
  int? id;
  String? location;
  String? assetExtension;
  String? assetName;
  String? assetPath;
  String? assetKey;
  double? createdTimestamp;
  Location? workspace;
  Location? parentFolder;

  AssetFile.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        assetExtension = map['assetExtension'],
        assetName = map['assetName'],
        assetPath = map['assetPath'],
        assetKey = map['assetKey'],
        createdTimestamp = map['createdTimestamp'],
        parentFolder = map['parentFolder'] != null
            ? Location.fromMap(map['parentFolder'])
            : null,
        workspace = map['workspace'] != null
            ? Location.fromMap(map['workspace'])
            : null;
}
