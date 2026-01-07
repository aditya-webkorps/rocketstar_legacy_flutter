class InputField {
  int? id;
  String? name;
  String? key;
  String? type;
  String? description;
  bool? fieldRequired;
  String fieldDefault;
  List? fileTypes;
  List<Options>? options;

  /// Creates InputField object from given Map object
  InputField.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        name = map['name'],
        key = map['key'],
        type = map['type'],
        description = map['description'],
        fieldRequired = map['required'],
        fieldDefault = map['default'] != null ? map['default'].toString() : "",
        fileTypes = map['fileTypes'],
        options = (map['options'] as List?)
            ?.map((option) => Options.fromMap(option))
            .toList();
}

class Options {
  String? name;
  String value;

  /// Creates Options object from given Map object
  Options.fromMap(Map<String, dynamic> map)
      : name = map['name'],
        value = map['value'].toString();
}
