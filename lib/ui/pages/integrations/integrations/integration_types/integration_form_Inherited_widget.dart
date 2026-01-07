import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart' show BehaviorSubject;

class IntegrationForm extends InheritedWidget {
  IntegrationForm({
    Key? key,
    required this.child,
  }) : super(key: key, child: child);

  final Widget child;
  final Map<String, TextEditingController> textFieldsControllers = {};
  final Map<String, int?> selectOptionValues = {};
  final TextEditingController nameController = TextEditingController();
  DateTime? _selectedDate;
  DateTime? get selectedDate => _selectedDate;

  final GlobalKey<FormState> formKey = new GlobalKey<FormState>();
  final IntegrationTileStyles styles = IntegrationTileStyles();
  final BehaviorSubject<bool> needUpdate = BehaviorSubject<bool>();

  void onDropdownItemSelected(int _value, Map? _field) {
    selectOptionValues[_field?['name']] = _value;
    needUpdate.sink.add(true);
  }

  void changeSelectedDate({DateTime? date}) {
    _selectedDate = date;
    selectOptionValues['expiresAt'] =
        (date?.millisecondsSinceEpoch ?? 0) ~/ 1000;
    needUpdate.sink.add(true);
  }

  Map getDatForApi() {
    Map<String, dynamic> _data = {};
    for (String key in textFieldsControllers.keys.toList()) {
      int index = textFieldsControllers.keys.toList().indexOf(key);
      if (index >= 0)
        _data[key] = textFieldsControllers.values.toList()[index].text;
    }
    for (String key in selectOptionValues.keys.toList()) {
      int index = selectOptionValues.keys.toList().indexOf(key);
      if (index >= 0) {
        _data[key] = selectOptionValues.values.toList()[index];
        if (key == 'clientDomain') _data[key] = _data[key].toString();
      }
    }
    _data['name'] = nameController.text;
    _data['workspaceId'] = AppModel().workspaces.selectedWorkspace?.id ?? '';

    return _data;
  }

  static IntegrationForm? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IntegrationForm>();

  @override
  bool updateShouldNotify(IntegrationForm oldWidget) => true;
}
