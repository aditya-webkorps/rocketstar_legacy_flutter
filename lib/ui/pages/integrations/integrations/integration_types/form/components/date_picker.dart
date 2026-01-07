import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/ui_functions/ui_functions.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_types/integration_form_Inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationDatePicker extends StatefulWidget {
  IntegrationDatePicker({Key? key}) : super(key: key);

  @override
  _IntegrationDatePickerState createState() => _IntegrationDatePickerState();
}

class _IntegrationDatePickerState extends State<IntegrationDatePicker> {
  final AppLocalizations _locals = AppLocalizations.of(GlobalContext.context)!;

  @override
  Widget build(BuildContext context) {
    final IntegrationForm _integrationForm = IntegrationForm.of(context)!;
    return Padding(
      padding: _integrationForm.styles.pickerTileVerticalPadding,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                  flex: 3,
                  child: Text(_locals.workspaceIntegrationExpirationLabel)),
              Container(
                width: _integrationForm.styles.datePickerIconSize *
                    _integrationForm.styles.pickerHeaderSpaceFactor,
              ),
              Expanded(flex: 2, child: Text(_locals.hour)),
              Expanded(flex: 2, child: Text(_locals.minutes)),
            ],
          ),
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: _DateFormTextField(
                  text: _integrationForm.selectedDate != null
                      ? DateHelper.mmddyyy
                          .format(_integrationForm.selectedDate!)
                      : '',
                ),
              ),
              Container(
                width: _integrationForm.styles.datePickerIconSize *
                    _integrationForm.styles.pickerHeaderSpaceFactor,
                child: _DateFormPickerButton(onSelect: (DateTime? _date) {
                  _integrationForm.changeSelectedDate(date: _date);
                  setState(() {});
                }),
              ),
              Expanded(
                flex: 4,
                child: _DateFormDropdowns(
                    selectedDate: _integrationForm.selectedDate,
                    onSelect: (DateTime? _date) {
                      _integrationForm.changeSelectedDate(date: _date);
                      setState(() {});
                    }),
              )
            ],
          ),
        ],
      ),
    );
  }
}

class _DateFormDropdowns extends StatelessWidget {
  final DateTime? selectedDate;
  final Function(DateTime?) onSelect;

  _DateFormDropdowns({
    Key? key,
    required this.selectedDate,
    required this.onSelect,
  }) : super(key: key);

  final IntegrationTileStyles _styles = IntegrationTileStyles();
  final AppLocalizations _locals = AppLocalizations.of(GlobalContext.context)!;

  @override
  Widget build(BuildContext context) {
    int hours = selectedDate?.hour ?? 0;
    int minutes = selectedDate?.minute ?? 0;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: _styles.pickerTileHeight,
            margin: _styles.hoursDropdownMarginRight,
            child: DropdownButton<int>(
              underline: Container(
                  height: _styles.pickerTileUnderlineHeight,
                  color: Theme.of(context).colorScheme.secondary),
              disabledHint: Text(
                  '$hours'.length == 1 ? '0$hours' : _locals.hour,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .displaySmall!
                      ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
              onChanged: (int? value) => onSelect(DateTime(
                selectedDate?.year ?? DateTime.now().year,
                selectedDate?.month ?? DateTime.now().month,
                selectedDate?.day ?? DateTime.now().day + 1,
                value ?? 0,
                selectedDate?.minute ?? 0,
              )),
              items: UiFunctions().generateHoursDropdown(),
              iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
              value: hours,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: _styles.pickerTileHeight,
            child: DropdownButton<int>(
              underline: Container(
                  height: _styles.pickerTileUnderlineHeight,
                  color: Theme.of(context).colorScheme.secondary),
              onChanged: (int? value) => onSelect(DateTime(
                selectedDate?.year ?? DateTime.now().year,
                selectedDate?.month ?? DateTime.now().month,
                selectedDate?.day ?? DateTime.now().day + 1,
                selectedDate?.hour ?? 0,
                value ?? 0,
              )),
              disabledHint: Text(
                  '$minutes'.length == 1 ? '0$minutes' : _locals.minutes,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .displaySmall!
                      ?.copyWith(color: Theme.of(context).colorScheme.secondary)),
              iconDisabledColor: Theme.of(context).scaffoldBackgroundColor,
              items: UiFunctions().generateMinutesDropdown(),
              value: minutes,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateFormPickerButton extends StatelessWidget {
  final Function(DateTime?) onSelect;

  const _DateFormPickerButton({
    Key? key,
    required this.onSelect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        primaryColor: Theme.of(context).scaffoldBackgroundColor,
        colorScheme: ColorScheme.light(secondary: Theme.of(context).primaryColorDark),
      ),
      child: Builder(
        builder: (BuildContext context) {
          return IconButton(
            icon: Icon(Icons.event,
                size: IntegrationTileStyles().datePickerIconSize),
            onPressed: () async {
              DateTime now = DateTime.now();
              DateTime? selectedDate = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: DateTime(1970),
                lastDate: DateTime(2200),
              );
              onSelect(selectedDate);
            },
          );
        },
      ),
    );
  }
}

class _DateFormTextField extends StatelessWidget {
  final String text;

  const _DateFormTextField({
    Key? key,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: TextEditingController(text: text),
      decoration: InputDecoration(
          hintText: AppLocalizations.of(GlobalContext.context)!.date,
          hintStyle: Theme.of(context)
              .primaryTextTheme
              .displaySmall!
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          border: UnderlineInputBorder(
              borderSide: BorderSide(
                  width: IntegrationTileStyles().pickerTileUnderlineHeight,
                  color: Theme.of(context).colorScheme.secondary))),
      readOnly: true,
    );
  }
}
