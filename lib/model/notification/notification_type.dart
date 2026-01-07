class NotificationType {
  int? id;
  String? name;
  String? description;
  String? icon;
  int? position;
  String? help;
  List? tags;
  List? inputFields;

  NotificationType({
    this.id,
    this.name,
    this.description,
    this.icon,
    this.position,
    this.help,
    this.tags,
    this.inputFields,
  });

  /// Creates NotificationType object from given Map object
  NotificationType.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        name = map['name'],
        description = map['description'],
        position = map['position'],
        help = map['help'],
        icon = map['icon'],
        tags = map['tags'],
        inputFields = map['inputFields'];

  NotificationType copyWith({
    String? name,
    String? description,
    String? icon,
    int? position,
    String? help,
    List<String>? tags,
    List? inputFields,
  }) {
    return NotificationType(
      id: this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      position: position ?? this.position,
      help: help ?? this.help,
      tags: tags ?? this.tags,
      inputFields: inputFields ?? this.inputFields,
    );
  }

  /// Converts the Schedule object to map
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.id != null) data['id'] = this.id;
    if (this.name != null) data['name'] = this.name;
    if (this.description != null) data['description'] = this.description;
    if (this.position != null) data['position'] = this.position;
    if (this.icon != null) data['icon'] = this.icon;
    if (this.help != null) data['help'] = this.help;
    if (this.tags != null) data['tags'] = this.tags;
    if (this.inputFields != null) data['inputFields'] = this.inputFields;
    return data;
  }
}
