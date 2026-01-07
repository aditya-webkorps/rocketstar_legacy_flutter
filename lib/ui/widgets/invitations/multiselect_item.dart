import 'package:boldcast_v3/model/user_invitations.dart';
import 'package:flutter/material.dart';

class MultiselectItem extends StatefulWidget {
  final UserInvitation invitation;
  final Function(bool) onTap;

  MultiselectItem({
    required this.invitation,
    required this.onTap,
  });

  @override
  _MultiselectItemState createState() => _MultiselectItemState();
}

class _MultiselectItemState extends State<MultiselectItem> {
  bool _value = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: _value,
        onChanged: (_) => onChange(),
        activeColor: Theme.of(context).primaryColor,
      ),
      title: Text(widget.invitation.accountName ?? ''),
      onTap: onChange,
    );
  }

  void onChange() {
    setState(() {
      _value = !_value;
    });
    widget.onTap(_value);
  }
}
