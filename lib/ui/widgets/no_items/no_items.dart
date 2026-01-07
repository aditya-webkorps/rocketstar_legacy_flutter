import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items_styles.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class NoItems extends StatelessWidget {
  final String title;
  final String subtitle;

  NoItems({
    required this.title,
    required this.subtitle,
  });

  final NoItemsStyles _styles = NoItemsStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _styles.contentPadding,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).primaryTextTheme.headlineMedium?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
                fontWeight: AppThemes.FONTWEIGHT_BOLD),
          ),
          const Divider(),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          const Divider(),
          Container(
            constraints: BoxConstraints(
              minWidth:
                  MediaQuery.of(context).size.width * _styles.buttonMinWidth,
              maxWidth:
                  MediaQuery.of(context).size.width * _styles.buttonMaxWidth,
            ),
            child: MaterialButton(
              shape: RoundedRectangleBorder(
                  borderRadius: _styles.buttonBorderRadius),
              child: Text(
                AppLocalizations.of(context)!.showMe.toUpperCase(),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .primaryTextTheme
                    .labelLarge
                    ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
              ),
              color: Theme.of(context).primaryColor,
              onPressed: () async {
                if (await canLaunch(BoldcastUrls().tutorials)) {
                  launch(BoldcastUrls().tutorials);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
