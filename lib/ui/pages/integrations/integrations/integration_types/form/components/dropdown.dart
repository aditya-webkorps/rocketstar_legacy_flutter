import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationDropdown extends StatelessWidget {
  final Map field;

  IntegrationDropdown({Key? key, this.field = const {}}) : super(key: key);

  final IntegrationTileStyles _styles = IntegrationTileStyles();

  @override
  Widget build(BuildContext context) {
    final IntegrationForm _integrationForm = IntegrationForm.of(context)!;
    final List<DropdownMenuItem<int>> _items = List.generate(
      field['options']?.length ?? 0,
      (index) {
        return DropdownMenuItem(
          child: Text('${field['options'][index]['name']}'),
          value: field['options'][index]['value'],
        );
      },
    );

    return Padding(
      padding: _styles.integrationDropdownPadding,
      child: DropdownButton<int>(
        items: _items,
        disabledHint: Container(),
        value: _integrationForm.selectOptionValues[field['name']],
        style: Theme.of(context)
            .primaryTextTheme
            .bodySmall
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        underline: Container(
          height: _styles.dropdownUnderlineHeight,
          color: Theme.of(context).colorScheme.secondary,
        ),
        onChanged: (dynamic _) {
          if (_ is int) _integrationForm.onDropdownItemSelected(_, field);
        },
        isExpanded: true,
        hint: Text(
          field['label'] ?? '',
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
      ),
    );
  }
}
