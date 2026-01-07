class SelectedDropdown {
  String? type;
  int? id;
  String? name;

  SelectedDropdown({
    required this.id,
    required this.name,
    required this.type,
  });

  /// Creates SelectedDropdown object from given Map object
  SelectedDropdown.fromMap(Map<String, dynamic> map)
      : type = map['type'],
        id = map['id'],
        name = map['name'];
}
