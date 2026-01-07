import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:flutter/material.dart';

class RecipientGroupsMultiselectDialog extends StatefulWidget {
  final Function(List<RecipientGroup?>)? onSave;
  final List<RecipientGroup?>? selectedGroups;

  RecipientGroupsMultiselectDialog({
    this.onSave,
    this.selectedGroups = const [],
  });

  @override
  _RecipientGroupsMultiselectDialogState createState() =>
      _RecipientGroupsMultiselectDialogState();
}

class _RecipientGroupsMultiselectDialogState
    extends State<RecipientGroupsMultiselectDialog> {
  Map<int?, Map> multiselectItems = {};
  Map<int?, Map> multiselectValues = {};
  List<RecipientGroup?>? selectedGroups;

  @override
  void initState() {
    super.initState();
    selectedGroups = [];
    AppModel().notifications.selectedNotification?.recipientGroups ??
        [].forEach((value) {
          if (value?.id != null) {
            multiselectValues[value.id] = {'id': value.id, 'location': value};
          }
        });
    selectedGroups = widget.selectedGroups;
    if (selectedGroups?.isNotEmpty ?? false) {
      multiselectValues = {};
      selectedGroups!.forEach((value) {
        if (value?.id != null) {
          multiselectValues[value!.id] = {
            'id': value.id,
            'location': Location(id: value.id, location: value.id.toString())
          };
        }
      });
    }
    AppModel().recipientsGroups.recipientGroups.forEach((key, value) {
      multiselectItems[key] = {
        'name': value!.groupName,
        'id': value.id,
        'location': Location(location: value.id.toString(), id: value.id)
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: (multiselectItems.values.toList()).map((group) {
            return CheckboxListTile(
              value: multiselectValues[group['id']] != null ? true : false,
              title: Text(group['name']),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() {
                    multiselectValues[group['id']] = group;
                  });
                } else if (!status && mounted) {
                  setState(() {
                    multiselectValues.remove(group['id']);
                  });
                }
              },
            );
          }).toList(),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations().cancel),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () {
                  List<Location?> _list = AppModel()
                          .notifications
                          .selectedNotification
                          ?.recipientGroups ??
                      [];
                  _list = List.generate(
                      multiselectValues.values.toList().length, (int index) {
                    return multiselectValues.values.toList()[index]['location'];
                  });

                  if (widget.onSave != null) {
                    List<RecipientGroup?> _selectedGroups = [];
                    _selectedGroups = List.generate(
                      multiselectValues.keys.length,
                      (index) => AppModel().recipientsGroups.recipientGroups[
                          multiselectValues.keys.toList()[index]],
                    );
                    widget.onSave!(_selectedGroups);
                  }
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        )
      ],
    );
  }
}

class RecipientsMultiselectDialog extends StatefulWidget {
  RecipientsMultiselectDialog();

  @override
  _RecipientsMultiselectDialogState createState() =>
      _RecipientsMultiselectDialogState();
}

class _RecipientsMultiselectDialogState
    extends State<RecipientsMultiselectDialog> {
  Map<int?, Map> multiselectItems = {};
  Map<int?, Map> multiselectValues = {};

  @override
  void initState() {
    super.initState();

    AppModel().notifications.selectedNotification!.recipients!.forEach((value) {
      if (value?.id != null) {
        multiselectValues[value!.id] = {'id': value.id, 'recipient': value};
      }
    });
    AppModel().recipients.allRecipients.forEach((value) {
      if (value != null) {
        multiselectItems[value.id] = {
          'name':
              '${value.streamUser?.firstName ?? ''} ${value.streamUser?.lastName ?? ''} ',
          'id': value.id,
          'recipient': value
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: (multiselectItems.values.toList()).map((recipient) {
            return CheckboxListTile(
              value: multiselectValues[recipient['id']] != null ? true : false,
              title: Text(recipient['name']),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() {
                    multiselectValues[recipient['id']] = recipient;
                  });
                } else if (!status && mounted) {
                  setState(() {
                    multiselectValues.remove(recipient['id']);
                  });
                }
              },
            );
          }).toList(),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations().cancel),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () {
                  AppModel().notifications.selectedNotification!.recipients =
                      List.generate(multiselectValues.values.toList().length,
                          (int index) {
                    return multiselectValues.values.toList()[index]
                        ['recipient'];
                  });

                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        )
      ],
    );
  }
}

class SchedulesMultiselectDialog extends StatefulWidget {
  final List<Schedule?>? scehdules;
  final Function(List<Schedule?>?) onSave;

  SchedulesMultiselectDialog({
    this.scehdules = const [],
    required this.onSave,
  });

  @override
  _SchedulesMultiselectDialogState createState() =>
      _SchedulesMultiselectDialogState();
}

class _SchedulesMultiselectDialogState
    extends State<SchedulesMultiselectDialog> {
  Map<int?, Schedule?> multiselectItems = {};
  Map<int?, Schedule?> multiselectValues = {};

  @override
  void initState() {
    super.initState();

    widget.scehdules?.forEach((value) {
      if (value?.id != null) {
        multiselectValues[value?.id] = value;
      }
    });
    AppModel().schedules.schedules?.forEach((value) {
      multiselectItems[value?.id] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      children: [
        Column(
          children: (multiselectItems.values.toList()).map((schedule) {
            if (schedule == null) return Container();
            return CheckboxListTile(
              value: multiselectValues[schedule.id] != null ? true : false,
              title: Text(schedule.scheduleName!),
              activeColor: Theme.of(context).primaryColor,
              onChanged: (bool? status) {
                if (status! && mounted) {
                  setState(() {
                    multiselectValues[schedule.id] = schedule;
                  });
                } else if (!status && mounted) {
                  setState(() {
                    multiselectValues.remove(schedule.id);
                  });
                }
              },
            );
          }).toList(),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              MaterialButton(
                child: Text(AppLocalizations().cancel),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              MaterialButton(
                child: Text(AppLocalizations.of(context)!.save),
                onPressed: () {
                  widget.onSave(multiselectValues.values.toList());

                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        )
      ],
    );
  }
}
