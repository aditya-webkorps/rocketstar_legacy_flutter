import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/user_personal.dart';
import 'package:boldcast_v3/ui/pages/home/profile/profile_details/profile_details_styles.dart';

class ProfileDetails extends StatefulWidget {
  final Function(bool, String) showLoadingFn;

  ProfileDetails({
    required Key key,
    required this.showLoadingFn,
  }) : super(key: key);

  @override
  ProfileDetailsState createState() => ProfileDetailsState();
}

class ProfileDetailsState extends State<ProfileDetails> {
  UserPersonal? userInfo;
  late StreamSubscription userInfoStrem;
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final TextEditingController firstnameTextEditingController =
      TextEditingController();
  final TextEditingController lastnameTextEditingController =
      TextEditingController();
  final TextEditingController phoneNumberTextEditingController =
      TextEditingController();
  final TextEditingController emailTextEditingController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final ProfileDetailStyles _styles = ProfileDetailStyles();

  @override
  void initState() {
    super.initState();
    // Start listnening user info stream.
    userInfoStrem =
        AppModel().user.userPersonalStream.listen((UserPersonal? _userInfo) {
      if (mounted) {
        setState(() {
          userInfo = _userInfo;
          firstnameTextEditingController.text = userInfo?.firstName ?? '';
          lastnameTextEditingController.text = userInfo?.lastName ?? '';
          phoneNumberTextEditingController.text = userInfo?.phoneNumber ?? '';
          emailTextEditingController.text = userInfo?.email ?? '';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: _styles.contentMarginHorizontal,
      child: Column(
        children: <Widget>[
          header(),
          emailField(),
          Form(
            key: _formKey,
            child: Column(children: [
              firstnameField(),
              lastnameField(),
              phoneNumberField(),
            ]),
          )
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: _styles.headerPaddingVertical,
      child: Row(
        children: [
          Expanded(
            child: Text(
              locals.profileDetails,
              textAlign: TextAlign.start,
              style: Theme.of(context).primaryTextTheme.headlineMedium,
            ),
          ),
        ],
      ),
    );
  }

  UserPersonal? getUser() {
    if (_formKey.currentState?.validate() ?? false) {
      return UserPersonal(
        firstName: firstnameTextEditingController.text,
        lastName: lastnameTextEditingController.text,
        phoneNumber: phoneNumberTextEditingController.text,
        isEmailEnabled: userInfo!.isEmailEnabled,
        isPhoneEnabled: userInfo!.isPhoneEnabled,
      );
    }
    return null;
  }

  bool checkPhoneNumberValidity() => RegExp(RegularExpressions.phoneNumber)
      .hasMatch(phoneNumberTextEditingController.text);

  Widget firstnameField() {
    return Container(
      margin: _styles.fieldsMarginVertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.firstname.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.bodySmall,
            textAlign: TextAlign.left,
          ),
          TextFormField(
            controller: firstnameTextEditingController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (String? value) {
              if (value?.trim().isEmpty ?? true)
                return locals.firstNameCannotBeEmpty;
              if (!RegExp(RegularExpressions.firstnameAndLastname)
                  .hasMatch(value!))
                return locals.firstnameCanOnlyContainvaluesFromAtoZ;

              return null;
            },
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget emailField() {
    return Container(
      margin: _styles.fieldsMarginVertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.email.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.bodySmall,
            textAlign: TextAlign.left,
          ),
          TextField(
            controller: emailTextEditingController,
            enabled: false,
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget phoneNumberField() {
    return Container(
      margin: _styles.fieldsMarginVertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.phoneNumber.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.bodySmall,
            textAlign: TextAlign.left,
          ),
          TextFormField(
            controller: phoneNumberTextEditingController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (String? value) {
              if (value?.trim().isEmpty ?? true)
                return locals.phoneNumberCannotBeEmpty;
              if (!RegExp(RegularExpressions.phoneNumber).hasMatch(value!))
                return locals.pleaseEnterValidPhoneNumber;

              return null;
            },
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Theme.of(context).colorScheme.secondary),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide:
                    BorderSide(color: Theme.of(context).primaryColorDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget lastnameField() {
    return Container(
      margin: _styles.fieldsMarginVertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.lastname.toUpperCase(),
            style: Theme.of(context).primaryTextTheme.bodySmall,
            textAlign: TextAlign.left,
          ),
          TextFormField(
            controller: lastnameTextEditingController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (String? value) {
              if (value?.trim().isEmpty ?? true)
                return locals.lastNameCannotBeEmpty;
              if (!RegExp(RegularExpressions.firstnameAndLastname)
                  .hasMatch(value!))
                return locals.lastnameCanOnlyContainvaluesFromAtoZ;

              return null;
            },
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColorDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Cancel listening stream
    userInfoStrem.cancel();
    super.dispose();
  }
}
