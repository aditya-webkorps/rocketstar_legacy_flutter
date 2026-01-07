import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/ui/pages/auth/auth_styles.dart';
import 'package:boldcast_v3/ui/pages/auth/login/login.dart';
import 'package:boldcast_v3/ui/pages/auth/sign_up/sign_up.dart';

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final PageController _pageController = PageController(initialPage: 0);
  final AuthStyles _styles = AuthStyles();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        scrollDirection: Axis.vertical,
        physics: NeverScrollableScrollPhysics(),
        controller: _pageController,
        children: [
          LoginPage(signUpButtonClicked: goToSignUp),
          SignUpPage(logInButtonClicked: goToLogIn),
        ],
      ),
    );
  }

  void goToSignUp() => _pageController.animateToPage(
        1,
        duration: _styles.pageViewAnimationDuration,
        curve: _styles.pageViewAnimationCurve,
      );

  void goToLogIn() => _pageController.animateToPage(
        0,
        duration: _styles.pageViewAnimationDuration,
        curve: _styles.pageViewAnimationCurve,
      );
}
