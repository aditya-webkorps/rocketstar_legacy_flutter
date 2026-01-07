import 'package:boldcast_v3/ui/widgets/resizable_button.dart';
import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/images.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/buttons_styles.dart';

class AppleButton extends StatelessWidget {
  final AuthMode authMode;

  const AppleButton({
    Key? key,
    required this.authMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final SocialButtonStyles _styles = SocialButtonStyles();

    return ResizableButton(
      onPressed: () async {
        if (await canLaunch(BoldcastUrls().appleLoginUrl))
          launch(BoldcastUrls().appleLoginUrl);
      },
      alignment: Alignment.center,
      color: Theme.of(context).secondaryHeaderColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(AppImages.apple, height: _styles.socialIconHeight),
          _styles.iconAntTitleDivider,
          Text(
            authMode == AuthMode.LogIn
                ? AppLocalizations.of(context)!.signInWithApple.toUpperCase()
                : AppLocalizations.of(context)!.signUpWithApple.toUpperCase(),
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          ),
        ],
      ),
    );
  }
}
