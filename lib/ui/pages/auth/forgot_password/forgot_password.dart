import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/auth_textfield.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/auth/forgot_password/forgot_password_styles.dart';
import 'package:boldcast_v3/ui/widgets/resizable_button.dart';
import 'package:boldcast_v3/ui/pages/auth/resizable_boldcast_icon.dart';

class ForgotPasswordPage extends StatefulWidget {
  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  // Fields controllers
  final TextEditingController _emailController = TextEditingController();
  late AppLocalizations locals;

  bool _emailLoading = false;

  final ForgotPasswordStyles _styles = ForgotPasswordStyles();

  // Form key
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();

  bool get emailIsValid => _emailFormKey.currentState?.validate() ?? false;
  TextTheme get textTheme => Theme.of(GlobalContext.context).primaryTextTheme;
  ThemeData get theme => Theme.of(GlobalContext.context);

  @override
  void initState() {
    super.initState();
    locals = AppLocalizations.of(GlobalContext.context)!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              height: MediaQuery.of(context).size.height *
                  _styles.backgroundHeightFactor,
              child: Image.asset(
                AppImages.loginBg,
              ),
            ),
          ),
          Container(
            height: MediaQuery.of(context).size.height,
            alignment: Alignment.center,
            child: GestureDetector(
              onTap: unFocusFields,
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: DynamicSize.largeScreenWidth,
                    minWidth: DynamicSize.smallScreenWidth,
                  ),
                  height: MediaQuery.of(context).size.height,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      const ResizableBoldcastIcon(),
                      _fields(),
                      _buttons(),
                    ],
                  ),
                ),
              ),
            ),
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
          Container(
            padding: _styles.fieldTitlePadding,
            child: Text(
              locals.dontRememberYourPassword,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .primaryTextTheme
                  .headlineMedium
                  ?.copyWith(color: Theme.of(context).primaryColorDark),
            ),
          ),
          Form(
            key: _emailFormKey,
            child: AuthInputField(
              controller: _emailController,
              inputType: TextInputType.emailAddress,
              labelText: locals.email,
              onEditingComplete: _reset,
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
            ),
          ),
          _styles.separator,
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

  Widget _buttons() {
    return Column(
      children: <Widget>[
        _sendEmailButton(),
        const Divider(color: Colors.transparent),
        _loginButton(),
        const Divider(color: Colors.transparent),
      ],
    );
  }

  Widget _sendEmailButton() {
    return ResizableButton(
      onPressed: !_emailLoading ? _reset : null,
      color: theme.primaryColor,
      child: Text(
        locals.sendEmail.toUpperCase(),
        textAlign: TextAlign.center,
        style: textTheme.headlineSmall?.copyWith(
            color: theme.scaffoldBackgroundColor,
            fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
      ),
    );
  }

  void _reset() async {
    unFocusFields();
    _emailFormKey.currentState?.validate();
    if (emailIsValid) {
      setState(() {
        _emailLoading = true;
      });
      await AppModel().auth.passwordReset(email: _emailController.text);
    }
    _emailLoading = false;
    if (mounted) setState(() {});
  }

  Widget _loginButton() {
    return MaterialButton(
      onPressed: Navigator.of(context).pop,
      child: Container(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              locals.readyToLogIn,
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
