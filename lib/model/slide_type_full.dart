class SlideTypeFull {
  int? id;
  String? name;
  String? description;
  String? icon;
  String? defaultName;
  int? position;
  String? help;
  List? tags;
  String? category;
  List? inputFields;
  List? advancedInput;
  bool? requiresEnterprise;
  bool? requiresProfessional;
  bool? allowOnMobile;
  bool? isBeta;

  /// Creates SlideTypeFull object from given Map object
  SlideTypeFull.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    name = map['name'];
    description = map['description'];
    icon = map['icon'];
    defaultName = map['defaultName'];
    position = map['position'];
    tags = map['tags'];
    help = map['help'];
    category = map['category'];
    inputFields = map['inputFields'] ?? [];
    advancedInput = map['advancedInput'];
    requiresEnterprise = map['requiresEnterprise'];
    requiresProfessional = map['requiresProfessional'] ?? false;
    isBeta = map['isBeta'] ?? false;
    allowOnMobile = map['allowOnMobile'];
  }
}
