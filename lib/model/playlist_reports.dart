class PlaylistReportModel {
  String? name;
  int? value;
  int? id;

  PlaylistReportModel({this.value, this.name});

  PlaylistReportModel.fromMap(Map<String, dynamic> map)
      : name = map['name'],
        id = map['id'],
        value = map['value'];
}
