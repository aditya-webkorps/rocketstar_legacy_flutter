import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/billing_page/billing_page_styles.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/management/app_model.dart';

class BillingPage extends StatefulWidget {
  // Account Id.
  final num accountId;

  final Function(bool, String) showLoading;

  BillingPage({
    required this.accountId,
    required this.showLoading,
  });

  @override
  _BillingPageState createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  final BillingPageStyles _styles = BillingPageStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: _styles.openInWebBrowserButtonVerticalMargin,
      child: TextButton(
        onPressed: _launchURL,
        style: TextButton.styleFrom(
          padding: _styles.openInWebBrowserButtonPadding,
          shape: RoundedRectangleBorder(
              borderRadius: _styles.openInWebBrowserButtonBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context)!.openInWebBrowser,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
        ),
      ),
    );
  }

  Future<void> _launchURL() async {
    widget.showLoading(true, 'billing_tab');
    UsersResponse<String> data = await AppModel().auth.getToken();
    widget.showLoading(false, 'billing_tab');

    // Get url
    String url =
        '${BoldcastUrls().baseUrl}${BoldcastUrls().accounts}${widget.accountId}${BoldcastUrls().billing}';

    if (data.error?.message == null &&
        (data.response?.trim().isNotEmpty ?? false)) {
      url += '?token=${data.response}';
    }

    if (await canLaunch(url)) {
      // Launch url.
      await launch(
        url,
        headers: {'Authorization': ApiHeaders.authorization},
      );
    } else {
      throw 'Could not launch $url';
    }
  }
}
