import 'package:boldcast_v3/model/integration_type.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/form/components/dropdown.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/form/components/textfield.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/form/dynamic_fields_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationDynamicFields extends StatefulWidget {
  final IntegrationType integration;
  final bool editable;

  const IntegrationDynamicFields({
    Key? key,
    required this.integration,
    this.editable = false,
  }) : super(key: key);

  @override
  _IntegrationDynamicFieldsState createState() =>
      _IntegrationDynamicFieldsState();
}

class _IntegrationDynamicFieldsState extends State<IntegrationDynamicFields> {
  late IntegrationForm _integrationForm;

  final DynamicFieldsStyles _styles = DynamicFieldsStyles();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Object>(
      stream: _integrationForm.needUpdate,
      builder: (context, snapshot) => ListView.builder(
        itemCount: widget.integration.fields?.length ?? 0,
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: _styles.contentPadding,
        itemBuilder: (context, index) {
          final Map? _field = widget.integration.fields?[index];
          Widget _child = Container();
          if (widget.editable &&
              (_field?['name'] == 'name' || _field?['name'] == 'clientDomain'))
            return _child;

          switch (_field?['type']) {
            case 'text':
              _integrationForm.textFieldsControllers[_field?['name']] ??=
                  TextEditingController(text: _field!['default']);
              _child = IntegrationTextField(field: _field ?? {});
              break;
            // case 'date':
            //   _child = IntegrationDatePicker(field: _field ?? {});
            // break;
            case 'select':
              _child = IntegrationDropdown(
                field: _field ?? {},
                key: ValueKey(_field?['id'] ?? ''),
              );
              break;
            case 'hidden':
              _integrationForm.textFieldsControllers[_field?['name']] ??=
                  TextEditingController(text: _field?['name']);
              break;
            case 'password':
              _integrationForm.textFieldsControllers[_field?['name']] ??=
                  TextEditingController(text: _field!['default']);
              _child = IntegrationTextField(field: _field ?? {});
          }
          return _child;
        },
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _integrationForm = IntegrationForm.of(context)!;
  }
}
