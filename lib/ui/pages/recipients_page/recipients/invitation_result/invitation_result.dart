import 'package:boldcast_v3/ui/pages/recipients_page/recipients/invitation_result/invitation_result_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/model/recipient/invitation_response.dart';

class InvitationResultWidget extends StatelessWidget {
  final List<InvitationResponse> results;
  InvitationResultWidget({required this.results});

  final InvitationResultStyles _styles = InvitationResultStyles();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        title(),
        header(),
        Expanded(
          child: ListView.separated(
            padding: _styles.scrollableSpacePaddingVertical,
            itemCount: results.length,
            separatorBuilder: (BuildContext context, int index) =>
                const Divider(),
            itemBuilder: (BuildContext context, int index) =>
                row(results[index]),
          ),
        )
      ],
    );
  }

  Widget title() {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    return Container(
      margin: _styles.titleMarginBottom,
      child: Text(
        AppLocalizations().inviteResults.toUpperCase(),
        style:
            theme.primaryTextTheme.bodySmall?.copyWith(color: theme.primaryColor),
      ),
    );
  }

  Widget header() {
    ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

    TextStyle _textStyle = theme.primaryTextTheme.bodyMedium?.copyWith(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD) ?? TextStyle(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD);

    return Row(
      children: <Widget>[
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            AppLocalizations().recipient,
            maxLines: 3,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Text(
            AppLocalizations().success,
            textAlign: TextAlign.center,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Text(
            AppLocalizations().error,
            textAlign: TextAlign.center,
            style: _textStyle,
          ),
        ),
      ],
    );
  }

  Widget row(InvitationResponse result) {
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;
    return Row(
      children: <Widget>[
        Expanded(
          flex: _styles.emailSectionFlexFactor,
          child: Text(
            result.email ?? '',
            maxLines: _styles.maxLines,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Icon(Icons.check_circle,
              color: result.success!
                  ? Theme.of(context).tabBarTheme.indicatorColor ?? Theme.of(context).primaryColor
                  : Colors.transparent),
        ),
        Expanded(
          flex: _styles.indicatorSectionFlexFactor,
          child: Icon(Icons.error,
              color: !result.success!
                  ? Theme.of(context).primaryColorDark
                  : Colors.transparent),
        ),
      ],
    );
  }
}
