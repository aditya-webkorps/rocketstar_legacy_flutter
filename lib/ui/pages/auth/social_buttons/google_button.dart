import 'package:boldcast_v3/ui/widgets/resizable_button.dart';
import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/images.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/buttons_styles.dart';

class GoogleButton extends StatelessWidget {
  final AuthMode authMode;

  const GoogleButton({
    Key? key,
    required this.authMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final SocialButtonStyles _styles = SocialButtonStyles();

    return ResizableButton(
      color: Theme.of(context).indicatorColor,
      onPressed: () async {
        if (await canLaunch(BoldcastUrls().googleLoginUrl))
          launch(BoldcastUrls().googleLoginUrl);
      },
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(AppImages.googleWithBackground,
              height: _styles.socialIconHeight),
          _styles.iconAntTitleDivider,
          Text(
            authMode == AuthMode.LogIn
                ? AppLocalizations.of(context)!.signInWithGoogle.toUpperCase()
                : AppLocalizations.of(context)!.signUpWithGoogle.toUpperCase(),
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
