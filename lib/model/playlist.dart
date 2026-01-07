import 'package:boldcast_v3/model/slide.dart';

class Playlist {
  int? id;
  String? location;
  String? playlistName;
  String? description;
  bool? isPublic;
  int? positionNumber;
  List? tags;
  List<Slide>? slides;
  String? urlPlayerKey;
  String? color;
  bool isLocked;

  Playlist({
    this.id,
    this.color,
    this.isLocked = false,
    this.description,
    this.isPublic,
    this.location,
    this.playlistName,
    this.positionNumber,
    this.slides,
    this.tags,
    this.urlPlayerKey,
  });

  /// Creates Playlist object from given Map object
  Playlist.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        location = map['location'],
        playlistName = map['playlistName'],
        description = map['description'],
        isPublic = map['isPublic'],
        isLocked = map['isLocked'] ?? false,
        positionNumber = map['positionNumber'],
        tags = map['tags'],
        urlPlayerKey = map['urlPlayerKey'],
        color = map['color'],
        slides = (map['slides'] as List)
            .map((assetFile) => Slide.fromMap(assetFile))
            .toList();

  Playlist copyWith({
    int? id,
    String? location,
    String? playlistName,
    String? description,
    bool? isPublic,
    int? positionNumber,
    List? tags,
    List<Slide>? slides,
    String? urlPlayerKey,
    String? color,
    bool? isLocked,
  }) {
    return Playlist(
      id: id ?? this.id,
      location: location ?? this.location,
      playlistName: playlistName ?? this.playlistName,
      description: description ?? this.description,
      isPublic: isPublic ?? this.isPublic,
      positionNumber: positionNumber ?? this.positionNumber,
      tags: tags ?? this.tags,
      slides: slides ?? this.slides,
      urlPlayerKey: urlPlayerKey ?? this.urlPlayerKey,
      color: color ?? this.color,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  /// Converts the Playlist object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.location != null) data['location'] = this.location;
    if (this.playlistName != null) data['playlistName'] = this.playlistName;
    if (this.description != null) data['description'] = this.description;
    if (this.isPublic != null) data['isPublic'] = this.isPublic;
    if (this.positionNumber != null)
      data['positionNumber'] = this.positionNumber;
    if (this.tags != null) data['tags'] = this.tags;
    if (this.isLocked != null) data['isLocked'] = this.isLocked;
    if (this.urlPlayerKey != null) data['urlPlayerKey'] = this.urlPlayerKey;
    if (this.color != null) data['color'] = this.color;
    if (this.slides != null) data['slides'] = [];
    return data;
  }
}
