import 'package:boldcast_v3/model/location.dart';

class SlideProperty {
  int? id;
  int? propertyId;
  String? propertyValue;
  Location slide;

  /// Creates SlidePropertyDictionary object from given Map object
  SlideProperty.fromMap(Map map)
      : id = map['id'],
        propertyId = map['propertyId'],
        propertyValue = map['propertyValue'],
        slide = Location.fromMap(map['location']);
}
