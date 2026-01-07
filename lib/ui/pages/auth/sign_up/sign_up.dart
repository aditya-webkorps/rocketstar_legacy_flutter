import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/apple_button.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/google_button.dart';
import 'package:boldcast_v3/ui/widgets/auth_textfield.dart';
import 'package:boldcast_v3/ui/pages/auth/sign_up/sign_up_styles.dart';
import 'package:boldcast_v3/ui/widgets/resizable_button.dart';
import 'package:boldcast_v3/ui/pages/auth/resizable_boldcast_icon.dart';

class SignUpPage extends StatefulWidget {
  final VoidCallback logInButtonClicked;
  SignUpPage({required this.logInButtonClicked});
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  // Fields controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Form key
  final GlobalKey<FormState> _emailKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _confirmPasswordKey = GlobalKey<FormState>();
  late AppLocalizations locals;

  bool get emailIsValid => _emailKey.currentState?.validate() ?? false;
  bool get passwordIsValid => _passwordKey.currentState?.validate() ?? false;
  bool get confirmPasswordIsValid =>
      _confirmPasswordKey.currentState?.validate() ?? false;

  TextTheme get textTheme => Theme.of(GlobalContext.context).primaryTextTheme;
  ThemeData get theme => Theme.of(GlobalContext.context);

  bool? termsAndConditionIsAccepted;
  bool isLoading = false;

  final SignUpStyles _styles = SignUpStyles();

  @override
  void initState() {
    super.initState();
    locals = AppLocalizations.of(GlobalContext.context)!;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Align(
          alignment: Alignment.topLeft,
          child: Container(
            height: MediaQuery.of(context).size.height *
                _styles.backgroundHeightFactor,
            child: Image.asset(AppImages.loginBg),
          ),
        ),
        GestureDetector(
          onTap: unFocusFields,
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: DynamicSize.largeScreenWidth,
                minWidth: DynamicSize.smallScreenWidth,
              ),
              child: ListView(
                children: <Widget>[
                  _topContent(),
                  _socialButtons(),
                  _styles.separator,
                  _fields(),
                  _termsAndCondition(),
                  _styles.separator,
                  _buttons(),
                ],
              ),
            ),
          ),
        ),
        if (isLoading)
          Container(
            height: MediaQuery.of(context).size.height,
            child: Dialogs().showLoading(),
          )
      ],
    );
  }

  Widget _buttons() {
    return Column(
      children: [
        _signUpButton(),
        _loginButton(),
        _styles.separator,
      ],
    );
  }

  Widget _topContent() {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: _styles.topContentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _styles.separator,
          _styles.separator,
          const ResizableBoldcastIcon(),
          Text(
            locals.signUp,
            style: Theme.of(context)
                .primaryTextTheme
                .headlineMedium
                ?.copyWith(color: Theme.of(context).primaryColorDark),
          ),
        ],
      ),
    );
  }

  void unFocusFields() {
    FocusScope.of(context).requestFocus(FocusNode());
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  Widget _fields() {
    return Padding(
      padding: _styles.pageContentPadding,
      child: Column(
        children: <Widget>[
          Form(
            key: _emailKey,
            child: AuthInputField(
              controller: _emailController,
              inputType: TextInputType.emailAddress,
              labelText: locals.email,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) => _emailKey.currentState?.validate(),
              onFocusChange: (bool _focused) {
                if (!_focused) _emailKey.currentState?.validate();
              },
              validator: (value) {
                if (!RegExp(RegularExpressions.email).hasMatch(value ?? ''))
                  return locals.pleaseEnterValidEmail;

                return null;
              },
            ),
          ),
          _styles.divider,
          Form(
            key: _passwordKey,
            child: AuthInputField(
              controller: _passwordController,
              inputType: TextInputType.visiblePassword,
              labelText: locals.password,
              obscureText: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) => _passwordKey.currentState?.validate(),
              onFocusChange: (bool _focused) {
                if (!_focused) _passwordKey.currentState?.validate();
              },
              validator: (value) {
                if (!RegExp(RegularExpressions.password).hasMatch(value ?? ''))
                  return locals.passwordIsNotStrongEnough;

                return null;
              },
            ),
          ),
          _styles.divider,
          Form(
            key: _confirmPasswordKey,
            child: AuthInputField(
              controller: _confirmPasswordController,
              inputType: TextInputType.visiblePassword,
              labelText: locals.confirmPassword,
              onEditingComplete: signup,
              obscureText: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) => _confirmPasswordKey.currentState?.validate(),
              onFocusChange: (bool _focused) {
                if (!_focused) _confirmPasswordKey.currentState?.validate();
              },
              validator: (value) {
                if (!RegExp(RegularExpressions.password).hasMatch(value ?? ''))
                  return locals.passwordIsNotStrongEnough;
                else if (value != _passwordController.text)
                  return locals.theProvidedPasswordsDoNotMatch;

                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  TextStyle getInputTextStyle(bool status) => textTheme.titleSmall?.copyWith(
        color: status ? theme.secondaryHeaderColor : theme.colorScheme.error,
      ) ?? TextStyle(
        color: status ? theme.secondaryHeaderColor : theme.colorScheme.error,
      );
  Color getTextInputColor(bool status) =>
      !status ? theme.secondaryHeaderColor : theme.colorScheme.error;

  Widget _signUpButton() {
    return ResizableButton(
      onPressed: !isLoading ? signup : null,
      color: Theme.of(context).primaryColor,
      child: Text(
        locals.signUp.toUpperCase(),
        textAlign: TextAlign.center,
        style: textTheme.headlineSmall?.copyWith(
            color: theme.scaffoldBackgroundColor,
            fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
      ),
    );
  }

  Widget _socialButtons() {
    return Column(
      children: [
        const AppleButton(authMode: AuthMode.SigUp),
        _styles.separator,
        const GoogleButton(authMode: AuthMode.SigUp),
      ],
    );
  }

  void signup() async {
    unFocusFields();

    // Validate form.
    _validateForm();

    // If terms and conditions is not accepted,
    // show error message and break function.
    if (termsAndConditionIsAccepted == null) {
      termsAndConditionIsAccepted ??= false;
      if (mounted) setState(() {});
      return;
    }

    // If form is valid, call SignUp function.
    if (termsAndConditionIsAccepted! &&
        emailIsValid &&
        passwordIsValid &&
        confirmPasswordIsValid) {
      if (mounted)
        setState(() {
          isLoading = true;
        });

      await AppModel()
          .auth
          .signup(
            credential1: _emailController.text,
            credential2: _passwordController.text,
            credential3: _confirmPasswordController.text,
            tocAccepted: termsAndConditionIsAccepted!,
          )
          .timeout(Duration(seconds: 10), onTimeout: () => false);

      if (mounted)
        setState(() {
          isLoading = false;
        });
    }
  }

  void _validateForm() {
    _emailKey.currentState?.validate();
    _passwordKey.currentState?.validate();
    _confirmPasswordKey.currentState?.validate();
  }

  Widget _termsAndCondition() {
    return Padding(
      padding: _styles.pageContentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            child: Row(
              children: [
                Checkbox(
                  value: termsAndConditionIsAccepted ?? false,
                  activeColor: theme.primaryColor,
                  onChanged: (_) {
                    unFocusFields();
                    termsAndConditionIsAccepted ??= false;
                    termsAndConditionIsAccepted = !termsAndConditionIsAccepted!;
                    setState(() {});
                  },
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: textTheme.bodyLarge,
                      children: [
                        TextSpan(
                          text: locals.iAcceptedThe,
                          semanticsLabel: locals.iAcceptedThe,
                        ),
                        TextSpan(
                          text: locals.termsAndConditions,
                          style: textTheme.bodyLarge
                              ?.copyWith(color: theme.indicatorColor),
                          recognizer: TapGestureRecognizer()
                            ..onTap =
                                () => launch(BoldcastUrls().termsAndConditions),
                        ),
                        TextSpan(text: locals.andThe),
                        TextSpan(
                          text: locals.privacyPolicy,
                          style: textTheme.bodyLarge
                              ?.copyWith(color: theme.indicatorColor),
                          recognizer: TapGestureRecognizer()
                            ..onTap =
                                () => launch(BoldcastUrls().privacyPolicy),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            onTap: () {
              termsAndConditionIsAccepted ??= false;
              termsAndConditionIsAccepted = !termsAndConditionIsAccepted!;
              setState(() {});
            },
          ),
          if (termsAndConditionIsAccepted != null &&
              !termsAndConditionIsAccepted!)
            Padding(
              padding: _styles.termsAndConditionErrorPadding,
              child: Text(
                locals.termsAndConditionsMustBeAccepted,
                style: getInputTextStyle(termsAndConditionIsAccepted!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _loginButton() {
    return MaterialButton(
      onPressed: widget.logInButtonClicked,
      child: Container(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              locals.alreadyHaveAnAccount,
              style: textTheme.bodyLarge?.copyWith(
                color: theme.secondaryHeaderColor,
              ),
            ),
            Text(
              locals.login.toUpperCase(),
              style: textTheme.bodyLarge?.copyWith(
                color: theme.indicatorColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
