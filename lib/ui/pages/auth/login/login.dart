import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/auth/login/login_styles.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/google_button.dart';
import 'package:boldcast_v3/ui/widgets/auth_textfield.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/auth/social_buttons/apple_button.dart';
import 'package:boldcast_v3/ui/widgets/resizable_button.dart';
import 'package:boldcast_v3/ui/pages/auth/resizable_boldcast_icon.dart';
import 'package:flutter/services.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback signUpButtonClicked;
  const LoginPage({required this.signUpButtonClicked});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Fields controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late AppLocalizations locals;

  bool _emailLoading = false;
  bool _formLoading = false;

  // Form key
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final LoginStyles _styles = LoginStyles();
  bool get emailIsValid => _emailFormKey.currentState?.validate() ?? false;
  bool get formIsValid => _formKey.currentState?.validate() ?? false;
  TextTheme get textTheme => Theme.of(GlobalContext.context).primaryTextTheme;
  ThemeData get theme => Theme.of(GlobalContext.context);

  bool _emailSubmitted = false;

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
                  _styles.separator,
                  _socialButtons(),
                  _styles.separator,
                  _fields(),
                  _styles.separator,
                  _styles.separator,
                  _loginButtons(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButtons() {
    return Column(
      children: [
        const AppleButton(authMode: AuthMode.LogIn),
        _styles.separator,
        const GoogleButton(authMode: AuthMode.LogIn),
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
            locals.login,
            style: Theme.of(context)
                .primaryTextTheme
                .headlineMedium
                ?.copyWith(color: Theme.of(context).primaryColorDark),
          ),
        ],
      ),
    );
  }

  Widget _fields() {
    return Padding(
      padding: _styles.pageContentPadding,
      child: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            Form(
                key: _emailFormKey,
                child: AuthInputField(
                  controller: _emailController,
                  inputType: TextInputType.emailAddress,
                  labelText: locals.email,
                  onEditingComplete: _login,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (_) => _emailFormKey.currentState?.validate(),
                  onFocusChange: (bool _focused) {
                    if (!_focused) _emailFormKey.currentState?.validate();
                  },
                  suffix: _emailLoading
                      ? CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation(theme.primaryColorLight))
                      : null,
                  validator: (value) {
                    if (!RegExp(RegularExpressions.email).hasMatch(value ?? ''))
                      return locals.pleaseEnterValidEmail;

                    return null;
                  },
                )),
            const Divider(color: Colors.transparent),
            if (_emailSubmitted)
              AuthInputField(
                controller: _passwordController,
                inputType: TextInputType.visiblePassword,
                obscureText: true,
                onEditingComplete: _login,
                labelText: locals.password,
                suffix: _formLoading
                    ? CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation(theme.primaryColorLight))
                    : null,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: (_) => _formKey.currentState?.validate(),
                onFocusChange: (bool _focused) {
                  if (!_focused) _formKey.currentState?.validate();
                },
                validator: (value) {
                  if (!RegExp(RegularExpressions.password)
                      .hasMatch(_passwordController.text)) {
                    return locals.passwordIsNotStrongEnough;
                  }
                  return null;
                },
              )
          ],
        ),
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

  Widget _loginButtons() {
    return Column(
      children: <Widget>[
        _loginButton(),
        _styles.separator,
        _forgotPasswordButton(),
        _styles.separator,
        _signUpButton(),
        _styles.separator,
      ],
    );
  }

  Widget _loginButton() {
    return ResizableButton(
      onPressed: !(_emailLoading || _formLoading) ? _login : null,
      color: Theme.of(context).primaryColor,
      child: Text(
        _emailSubmitted ? locals.login.toUpperCase() : locals.continueText,
        textAlign: TextAlign.center,
        style: textTheme.headlineSmall?.copyWith(
            color: theme.scaffoldBackgroundColor,
            fontWeight: AppThemes.FONTWEIGHT_SEMI_BOLD),
      ),
    );
  }

  Widget _forgotPasswordButton() {
    return ResizableButton(
      onPressed: () {
        unFocusFields();
        Navigator.of(context).pushNamed(AppRoutes.forgotPassword);
      },
      hasBorder: true,
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Text(
        locals.forgotPassword.toUpperCase(),
        textAlign: TextAlign.center,
        style: textTheme.headlineSmall?.copyWith(
            color: theme.primaryColor, fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
      ),
    );
  }

  void unFocusFields() {
    FocusScope.of(context).requestFocus(FocusNode());
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  void _login() async {
    // Close Keyboard.
    unFocusFields();

    // Validate.
    _emailFormKey.currentState?.validate();
    _formKey.currentState?.validate();

    if (emailIsValid && !_emailSubmitted) {
      setState(() {
        _emailLoading = true;
      });

      bool? _value =
          await AppModel().auth.enterEmail(email: _emailController.text);

      if (!(_value ?? true)) _emailSubmitted = !_value!;
    } else if (_emailSubmitted && emailIsValid && formIsValid) {
      setState(() {
        _formLoading = true;
      });
      bool _success = await AppModel()
          .auth
          .login(
              credential1: _emailController.text,
              credential2: _passwordController.text)
          .timeout(Duration(seconds: 10), onTimeout: () => false);
      if (_success) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      }
    }
    _formLoading = false;
    _emailLoading = false;
    if (mounted) setState(() {});
  }

  Widget _signUpButton() {
    return MaterialButton(
      onPressed: () {
        unFocusFields();
        widget.signUpButtonClicked();
      },
      child: Container(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              locals.dontHaveAnAccount,
              style: textTheme.bodyLarge?.copyWith(
                color: theme.secondaryHeaderColor,
              ),
            ),
            Text(
              locals.signUp.toUpperCase(),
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
