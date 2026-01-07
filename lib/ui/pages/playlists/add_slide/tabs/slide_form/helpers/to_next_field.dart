import 'dart:convert';

import 'package:boldcast_v3/model/slide_type_full.dart';

class ToNextField {
  ///
  /// [getNext] function try to get and return the current field's
  /// next field, using field keys.
  ///
  /// Function gets 3 arguments:
  ///   * `required Map field`,
  ///   * `required SlideTypeFull? type`,
  ///
  /// Function returns next field, as type `Map?.`
  ///
  Map? getNext({
    required Map field,
    required SlideTypeFull? type,
    Map<String, String> selectedValues = const {},
  }) {
    Map? nextField = (type?.inputFields ?? []).firstWhere(
      (element) {
        bool _matched = ((element['key'] is String) &&
            (element['key'] as String).isNotEmpty &&
            (element['key'] == field['for']));
        String _forValue = ((field['for'] ?? '') as String).endsWith('s')
            ? (field['for'] ?? '').substring(0, (field['for'] ?? '').length - 1)
            : field['for'] ?? '';
        return _matched || _forValue == element['key'];
      },
      orElse: () => null,
    );

    if (field['id'] == 10 && type?.id == 19) {
      var _selectedType = selectedValues[field['key']];
      for (var item in field['options']) {
        if ("${item['value']}" == '$_selectedType') {
          String _name = "${item['name']}".trim().toLowerCase();
          _name = _name.substring(0, _name.length - 1);
          nextField = (type?.inputFields as List).firstWhere(
            (element) => element['name'].trim().toLowerCase() == _name,
            orElse: () => {},
          );
          break;
        }
      }
    }

    return nextField;
  }

  ///
  /// [getNextFieldUrl] function try to get and return the next field's `URL`
  /// using field `key` and `from`.
  ///
  /// Function gets 3 arguments:
  ///   * `required Map field`,
  ///   * `required SlideTypeFull? type`,
  ///   * `required Map<String, String> selectedValues` (key is field['key'],
  ///   * `String? initialUrl`,
  /// value is this key's selected value).
  ///
  /// Function returns next field's url, as type `String?`
  ///
  String? getNextFieldUrl({
    required Map field,
    required SlideTypeFull? type,
    required Map<String, String> selectedValues,
    String? initialUrl,
  }) {
    Map next = getNext(field: field, type: type) ?? {};
    initialUrl ??= next['from'];
    // initialUrl = next['from'];

    for (String key in selectedValues.keys.toList()) {
      String value = selectedValues.values
          .toList()[selectedValues.keys.toList().indexOf(key)];
      initialUrl = initialUrl?.replaceAll('\${$key}', value);
    }

    ///
    /// If id is matching PowerBi Object type, get and change type inside url.
    ///
    if (field['id'] == 10 && type?.id == 19) {
      for (var item in field['options']) {
        if (item['value'].toString() ==
                selectedValues[field['key']].toString() &&
            item['name'].isNotEmpty) {
          initialUrl = initialUrl?.replaceAll(
            '/dashboards/',
            "/${item['name'].toLowerCase()}/",
          );
          break;
        }
      }
    }

    return initialUrl;
  }

  ///
  /// [getNextField] function try to get and return the current field's
  /// next field, by incrementing it's id, exept `Facebook`.
  ///
  /// For `Facebook` function uses `typeId` parameter in `values` variable.
  /// When above-mentioned value is `1`, then next field should be `Group`,
  /// else if the value is `2`, then next field should be `Page`,
  ///
  /// Function gets 3 arguments:
  ///   * `required Map field`,
  ///   * `required SlideTypeFull? type`,
  ///   * `Map values = const {}` depending values.
  ///
  /// Function returns next field, as type `Map?.`
  ///
  // Map? _getNextField({
  //   required Map field,
  //   required SlideTypeFull? type,
  //   Map values = const {},
  // }) {
  //   Map? nextField;
  //   try {
  //     int? _id;
  //     if (field['id'] is int)
  //       _id = field['id'];
  //     else if (field['id'] is String) _id = int.tryParse(field['id']);

  //     if (_id != null) {
  //       // Try to get next field by incrementing Id.
  //       nextField = (type?.inputFields ?? []).firstWhere(
  //         (element) => element['id'] == _id! + 1,
  //         orElse: () => null,
  //       );
  //     }

  //     /// If type is Facebook, check selected type Id,
  //     /// and depending on it, get `Group` or `Page` types.
  //     if (type?.id == 67 && field['key'] == 'objecttype') {
  //       if (values['typeId'].toString() == '1') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['key'] == 'group',
  //           orElse: () => null,
  //         );
  //       } else if (values['typeId'].toString() == '2') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['key'] == 'page',
  //           orElse: () => null,
  //         );
  //       }
  //     }

  //     /// Get Grafana dashboard field.
  //     else if (type?.id == 36 && field['key'] == 'grafana') {
  //       nextField = (type?.inputFields ?? []).firstWhere(
  //         (element) => element['id'].toString() == '7',
  //         orElse: () => null,
  //       );
  //     } else if (type?.id == 48 && field['id'].toString() == '1') {
  //       nextField = (type?.inputFields ?? []).firstWhere(
  //         (element) => element['id'].toString() == '6',
  //         orElse: () => null,
  //       );
  //     } else if (type?.id == 48 && field['id'].toString() == '6') {
  //       nextField = (type?.inputFields ?? []).firstWhere(
  //         (element) => element['id'].toString() == '2',
  //         orElse: () => null,
  //       );
  //     }

  //     /// Get Office Calendar next field.
  //     else if (type?.id == 16 && field['id'].toString() == '1') {
  //       nextField = (type?.inputFields ?? []).firstWhere(
  //         (element) => element['id'].toString() == '3',
  //         orElse: () => null,
  //       );
  //     }

  //     /// Get PowerBi type next field.
  //     else if (type?.id == 19) {
  //       if (field['id'].toString() == '5') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['id'].toString() == '9',
  //           orElse: () => null,
  //         );
  //       } else if (field['id'].toString() == '10' &&
  //           values['typeId'].toString() == '1') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['id'].toString() == '12',
  //           orElse: () => null,
  //         );
  //       } else if (field['id'].toString() == '10' &&
  //           values['typeId'].toString() == '2') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['id'].toString() == '11',
  //           orElse: () => null,
  //         );
  //       } else if (field['id'].toString() == '10' &&
  //           values['typeId'].toString() == '3') {
  //         nextField = (type?.inputFields ?? []).firstWhere(
  //           (element) => element['id'].toString() == '11',
  //           orElse: () => null,
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('$e');
  //   }

  //   return nextField;
  // }
}
