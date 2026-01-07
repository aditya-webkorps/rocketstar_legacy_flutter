import 'enums.dart';

import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/regexp.dart';
import 'package:boldcast_v3/localization/localization.dart';

class SlideFormValidators {
  final AppLocalizations? locals;
  SlideFormValidators()
      : locals = AppLocalizations.of(
            AppKeys.navigatorKey.currentState!.overlay!.context);

  String? inputValidator({
    required String text,
    required Map field,
  }) {
    bool requiredField = field['required'] ??= false;
    if (requiredField) {
      if (text.trim().isEmpty) {
        return '${field['name']} ${locals!.cannotBeEmpty}';
      }
    }
    if (field['type'] == InputFieldType_Number) {
      String? message = locals!.pleaseEnterNumbersOnly;
      if (RegExp(RegularExpressions.integer as String).hasMatch(text)) {
        message = null;
      }
      return message;
    } else if (field['type'] == InputFieldType_Textarea) {
      String? message;
      if (text.length > 2000) message = locals!.max2000Character;
      return message;
    }
    return null;
  }

  String? selectOptionValidator({
    required int? value,
    required Map field,
  }) {
    if (value == null && field['required']) {
      return '${field['name']} ${locals!.cannotBeEmpty}';
    }
    return null;
  }

  String? assetValidator({
    required String? text,
    required Map field,
  }) {
    String? message = locals!.plaeseSelectFile;
    bool requiredField = field['required'] ??= false;

    if (!requiredField) {
      message = null;
      return message;
    }

    if (text != null && text.isNotEmpty) {
      message = null;
    }

    return message;
  }

  String? dateValidator({
    required String? date,
    required Map field,
  }) {
    String? message;
    if (field['required'] && date == null) {
      message = '${field['name']} ${locals!.cannotBeEmpty}';
    }

    return message;
  }

  String? timeValidator({
    required String? time,
    required Map field,
  }) {
    String? message;
    if (field['required'] && time == null) {
      message = '${field['name']} ${locals!.cannotBeEmpty}';
    }

    return message;
  }

  String? multiselectValidator({
    required String? fieldValue,
    required Map field,
  }) {
    String? message;
    if (fieldValue == null || fieldValue.trim().isEmpty) {
      message = '${field['name']} ${locals!.cannotBeEmpty}';
    }
    return message;
  }

  String? oauthSelectOptionValidator({
    required String? text,
    required Map field,
  }) {
    String? errorText;
    if (!field['required']) return errorText;

    if ('$text' == 'null' || (text?.isEmpty ?? false))
      errorText = '${field['name']} ${locals!.cannotBeEmpty}';

    return errorText;
  }

  String? oauthSearchValidator({
    required String? text,
    required Map field,
  }) {
    String? errorText;
    if (!field['required']) return errorText;

    if ('$text' == 'null' || (text?.isEmpty ?? false))
      errorText = '${field['name']} ${locals!.cannotBeEmpty}';

    return errorText;
  }

  String? slideDurationValidator({required String text}) {
    String? message = locals!.pleaseEnterNumbersOnly;

    if (text.isEmpty) {
      message = locals!.slideDurationCannotBeEmpty;
      return message;
    }
    if (RegExp(RegularExpressions.integer as String).hasMatch(text)) {
      message = null;
    }

    return message;
  }
}
