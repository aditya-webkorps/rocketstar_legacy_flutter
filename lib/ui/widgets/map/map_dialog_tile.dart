import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:flutter/material.dart';

class MapDialogTile extends StatelessWidget {
  final Image icon;
  final Device? device;

  MapDialogTile({
    required this.device,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Image _icon = icon;
    String? _lastSeenDate;
    if (device?.isDisconnected ?? false) {
      _icon = Image(image: icon.image);

      DateTime _date = DateTime.fromMicrosecondsSinceEpoch(
          1000 * (device?.lastCheckinTimestamp?.toInt() ?? 0));

      if (_date.millisecondsSinceEpoch != 0)
        _lastSeenDate = DateHelper.mmddyyyyWithJM.format(_date);
    } else if (device?.deviceStatus?.id == 2) {
      _icon = Image(
        image: icon.image,
        color: Theme.of(context).primaryColorLight,
      );
    } else if (device?.deviceStatus?.id == 1) {
      _icon = Image(
        image: icon.image,
        color: AppThemes.green,
      );
    }

    return ListTile(
      leading: _icon,
      title: Text(
        device?.deviceName ?? '',
        style: Theme.of(context).primaryTextTheme.titleMedium?.copyWith(
              color: AppThemes.darkBlue,
              fontWeight: AppThemes.FONTWEIGHT_BOLD,
            ),
      ),
      subtitle: _lastSeenDate != null
          ? Text(
              '${AppLocalizations.of(context)!.lastSeen} $_lastSeenDate',
              style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
                    color: AppThemes.darkBlue,
                  ),
            )
          : null,
      onTap: () {
        if (device != null)
          Navigator.of(context).push(AppRoutes.editDevice(device: device));
      },
    );
  }
}
