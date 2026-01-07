import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items_styles.dart';
import 'package:flutter/material.dart';

class PermissionMessage extends StatelessWidget {
  const PermissionMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: NoItemsStyles().contentPadding,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context)!.permissionMessageTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).primaryTextTheme.labelLarge?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_EXTRA_BOLD),
          ),
          Text(
            AppLocalizations.of(context)!.permissionMessageSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
          ),
        ],
      ),
    );
  }
}
