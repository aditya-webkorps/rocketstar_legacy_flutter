import 'package:boldcast_v3/model/location.dart';

class Workspace {
  num? id;
  String? location;
  String? workspaceName;
  List<Location> members;
  List<Location> playlists;
  List<Location> deviceGroups;
  List<Location> schedules;
  List<Location> assetFolders;
  List<Location> assetFiles;
  Location account;
  List<Location> groups;

  /// Creates Device object from given Map object
  Workspace.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        workspaceName = map['workspaceName'],
        account = Location.fromMap(map['account']),
        assetFiles = (map['assetFiles'] as List)
            .map((assetFile) => Location.fromMap(assetFile))
            .toList(),
        members = (map['members'] as List)
            .map((member) => Location.fromMap(member))
            .toList(),
        playlists = (map['playlists'] as List)
            .map((playlist) => Location.fromMap(playlist))
            .toList(),
        deviceGroups = (map['deviceGroups'] as List)
            .map((deviceGroup) => Location.fromMap(deviceGroup))
            .toList(),
        schedules = (map['schedules'] as List)
            .map((schedule) => Location.fromMap(schedule))
            .toList(),
        assetFolders = (map['assetFolders'] as List)
            .map((assetFolder) => Location.fromMap(assetFolder))
            .toList(),
        groups = (map['groups'] as List)
            .map((group) => Location.fromMap(group))
            .toList();
}
