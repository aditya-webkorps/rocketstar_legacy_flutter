import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/slide_form_validators.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationTextField extends StatelessWidget {
  final Map field;

  const IntegrationTextField({Key? key, this.field = const {}})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final IntegrationForm _integrationForm = IntegrationForm.of(context)!;
    return TextFormField(
      controller: _integrationForm.textFieldsControllers[field['name']]!,
      enabled: !(field['disabled'] ?? false),
      obscureText: field['type'] == 'password',
      decoration: InputDecoration(
        labelText: field['label'] ?? '',
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        hintText: field['name'],
        hintStyle: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
            ),
      ),
      validator: (_) => SlideFormValidators().inputValidator(
        text: _ ?? '',
        field: field,
      ),
    );
  }
}

class IntegrationNameField extends StatelessWidget {
  const IntegrationNameField({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: IntegrationForm.of(context)?.nameController,
      decoration: InputDecoration(
        labelText: 'Name',
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        hintText: 'name',
        hintStyle: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
            ),
      ),
    );
  }
}
