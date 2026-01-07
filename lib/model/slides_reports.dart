class SlideReportModel {
  String name;
  int value;

  SlideReportModel({required this.name, required this.value});

  SlideReportModel.fromMap(Map<String, dynamic> map)
      : name = map['name'] ?? '',
        value = map['value'] ?? 0;
}
