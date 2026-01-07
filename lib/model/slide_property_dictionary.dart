class SlidePropertyDictionary {
  Map? a;
  Map? b;

  /// Creates SlidePropertyDictionary object from given Map object
  SlidePropertyDictionary.fromMap(Map<String, dynamic> map)
      : a = map['1'],
        b = map['2'];
}
