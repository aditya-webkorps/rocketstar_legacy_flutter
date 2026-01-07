import 'dart:async';
import 'dart:ui';

import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:boldcast_v3/ui/widgets/appbar/appbar_styles.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/billing/billing_info.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/account_status/account_status_styles.dart';

class AccountStatusBar extends StatefulWidget implements PreferredSizeWidget {
  @override
  State<StatefulWidget> createState() => _AccountStatusBar();

  const AccountStatusBar();

  @override
  Size get preferredSize {
    final AppBarStyles styles = AppBarStyles();

    Size size = Size(window.physicalSize.width, styles.appbarMessageHeight);
    if (AppModel().ui.deviceIsIpad) {
      size = Size(window.physicalSize.width, styles.appbarMessageHeightInIpad);
    }
    return size;
  }
}

class _AccountStatusBar extends State<AccountStatusBar> {
  late AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  StreamSubscription? billingStreamSubscription;
  BillingInfo? billingInfo;
  final AccountStatusStyles _accountStyles = AccountStatusStyles();
  final AppBarStyles _appBarStyles = AppBarStyles();

  @override
  void initState() {
    billingStreamSubscription =
        AppModel().accounts.billingInfoStream.listen((info) {
      if (mounted) setState(() => billingInfo = info);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Get User Account and billing info
    String infoSection = '';
    Color? backgroundColor;

    // this needs to be done sychnronously
    if ((billingInfo?.trialEnd ?? 0) > 0) {
      DateTime? _date = DateTime.fromMillisecondsSinceEpoch(
          billingInfo!.trialEnd!.toInt() * 1000,
          isUtc: true);

      String _formattedDate = DateFormat('MMM dd, yyyy').format(_date);

      // trial is ending
      infoSection = locals.trialEndMessage +
          " $_formattedDate. " +
          locals.trialEndMessage2;
      backgroundColor = _appBarStyles.messageColor;
    } else if ((billingInfo?.isActive ?? false) &&
        (billingInfo?.subscriptionEnd ?? 0) > 0) {
      DateTime? _date = DateTime.fromMillisecondsSinceEpoch(
          billingInfo!.subscriptionEnd!.toInt() * 1000,
          isUtc: true);

      String _formattedDate = DateFormat('MMM dd, yyyy').format(_date);
      // subscription is ending
      infoSection = locals.subscriptionEndMessage + " $_formattedDate. ";
      backgroundColor = _appBarStyles.errorColor;
    } else if (!(billingInfo?.isActive ?? true)) {
      // subscription is cancelled
      infoSection = locals.nonActiveSubscription;
      backgroundColor = _appBarStyles.errorColor;
    }

    if (infoSection.isEmpty) return _accountStyles.emptyWidget;

    return Container(
      child: Center(
        child: Text(
          infoSection,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
      height: _appBarStyles.appbarHeight,
      decoration: BoxDecoration(color: backgroundColor),
      width: window.physicalSize.width,
    );
  }

  @override
  void dispose() {
    billingStreamSubscription?.cancel();
    super.dispose();
  }
}
