import 'package:boldcast_v3/model/slide.dart';

class PlaylistTemplate {
  int? id;
  String? playlistName;
  List<Slide> slides;

  /// Creates PlaylistTemplate object from given Map object
  PlaylistTemplate.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        playlistName = map['playlistName'],
        slides = (map['slides'] as List)
            .map((assetFile) => Slide.fromMap(assetFile))
            .toList();
}
