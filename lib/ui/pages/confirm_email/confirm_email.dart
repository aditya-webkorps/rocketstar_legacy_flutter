import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';

import 'package:boldcast_v3/ui/pages/confirm_email/confirm_email_styles.dart';

class ConfirmEmailPage extends StatefulWidget {
  @override
  _ConfirmEmailPageState createState() => _ConfirmEmailPageState();
}

class _ConfirmEmailPageState extends State<ConfirmEmailPage> {
  late AppLocalizations locals;

  TextEditingController emailController = new TextEditingController();
  bool _isLoading = false;

  final ConfirmEmailStyles _styles = ConfirmEmailStyles();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: appBar(),
        body: SingleChildScrollView(child: _buildPageContent()),
      ),
    );
  }

  Widget _buildPageContent() {
    return Center(
      child: Container(
        margin: _styles.contentPadding,
        child: Column(
          children: <Widget>[
            Text(
              locals.verifyEmailOne,
              textAlign: TextAlign.center,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).secondaryHeaderColor,
                  ),
            ),
            Text(
              locals.verifyEmailTwo,
              textAlign: TextAlign.center,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).secondaryHeaderColor,
                  ),
            ),
            resendButton(),
            continueButton()
          ],
        ),
      ),
    );
  }

  Widget resendButton() {
    return Container(
      margin: _styles.contentPadding,
      child: Column(
        children: <Widget>[
          Container(
            margin: _styles.resendTextFieldPadding,
            child: TextFormField(
              autocorrect: false,
              decoration: InputDecoration(hintText: locals.email),
              controller: emailController,
            ),
          ),
          ClipRRect(
            borderRadius: _styles.buttonBorderRadius,
            child: Container(
              decoration: !_isLoading
                  ? BoxDecoration(gradient: AppThemes.appbarBackgroundGradient)
                  : BoxDecoration(color: Theme.of(context).colorScheme.secondary),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  hoverColor: Colors.yellow,
                  onTap: !_isLoading
                      ? () async {
                          setState(() {
                            _isLoading = true;
                          });

                          // resend invitation
                          await AppModel()
                              .auth
                              .resendEmailVerification(emailController.text);

                          setState(() {
                            _isLoading = false;
                          });
                        }
                      : null,
                  child: Container(
                    margin: _styles.buttonsTextMargin,
                    child: Text(
                      AppLocalizations.of(context)!.verifyEmailResend,
                      style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                            fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                            color: Theme.of(context).scaffoldBackgroundColor,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget continueButton() {
    return Container(
        margin: _styles.continueButtonMargin,
        child: ClipRRect(
          borderRadius: _styles.buttonBorderRadius,
          child: Container(
            decoration:
                BoxDecoration(gradient: AppThemes.appbarBackgroundGradient),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                hoverColor: Colors.yellow,
                onTap: () async {
                  // move into app
                  AppModel().ui.changePage(removeAll: true);
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.auth, (_) => false);
                },
                child: Container(
                  margin: _styles.buttonsTextMargin,
                  child: Text(
                    AppLocalizations.of(context)!.verifyEmailContinue,
                    style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                          fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                          color: Theme.of(context).scaffoldBackgroundColor,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }

  PreferredSize appBar() {
    return PreferredSize(
      preferredSize:
          Size(MediaQuery.of(context).size.width, _styles.appBarHeight),
      child: Container(
        decoration: BoxDecoration(gradient: AppThemes.appbarBackgroundGradient),
        child: AppBar(
          backgroundColor: Colors.transparent,
          title: Image.asset(AppImages.logo, height: _styles.iconsSize),
          centerTitle: true,
          elevation: _styles.appBarElevation,
          actions: <Widget>[trailingIcon()],
        ),
      ),
    );
  }

  Widget trailingIcon() {
    return GestureDetector(
      child: Container(
        margin: _styles.iconsMargin,
        padding: _styles.iconsPadding,
        height: _styles.iconsSize,
        width: _styles.iconsSize,
        decoration: _styles.iconsDecoration,
        child: Image.asset(AppImages.logoutWhite),
      ),
      onTap: AppModel().auth.logout,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    locals = AppLocalizations.of(context)!;
  }
}
