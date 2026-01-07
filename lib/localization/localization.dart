import 'dart:async';

import 'package:boldcast_v3/l10n/messages_all.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  static Future<AppLocalizations> load(Locale locale) {
    final String name =
        locale.countryCode == null ? locale.languageCode : locale.toString();
    final String localeName = Intl.canonicalizedLocale(name);

    return initializeMessages(localeName).then((bool _) {
      Intl.defaultLocale = localeName;
      return new AppLocalizations();
    });
  }

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  String get displayYourMessageBroadly {
    return Intl.message(
      'DisPLAY your message BROADLY',
      name: 'displayYourMessageBroadly',
      desc: 'displayYourMessageBroadly',
    );
  }

  String get playYourMessageBroadly {
    return Intl.message(
      'PLAY your message BOLDly',
      name: 'playYourMessageBroadly',
      desc: 'playYourMessageBroadly',
    );
  }

  String get everythingYouNeedToCreate {
    return Intl.message(
      'Smart. Simple. BOLD.',
      name: 'everythingYouNeedToCreate',
      desc: 'everythingYouNeedToCreate',
    );
  }

  String get emailAddress {
    return Intl.message(
      'Email Address',
      name: 'emailAddress',
      desc: 'emailAddress',
    );
  }

  String get pleaseEnterValidEmail {
    return Intl.message(
      'Please enter valid e-mail',
      name: 'pleaseEnterValidEmail',
      desc: 'pleaseEnterValidEmail',
    );
  }

  String get password {
    return Intl.message(
      'Password',
      name: 'password',
      desc: 'password',
    );
  }

  String get continueText {
    return Intl.message(
      'Continue',
      name: 'continueText',
      desc: 'continueText',
    );
  }

  String get pleaseEnterPassword {
    return Intl.message(
      'Please enter password',
      name: 'pleaseEnterPassword',
      desc: 'pleaseEnterPassword',
    );
  }

  String get passwordIsNotStrongEnough {
    return Intl.message(
      'Password is not strong enough',
      name: 'passwordIsNotStrongEnough',
      desc: 'passwordIsNotStrongEnough',
    );
  }

  String get theProvidedPasswordsDoNotMatch {
    return Intl.message(
      'The provided passwords do not match.',
      name: 'theProvidedPasswordsDoNotMatch',
      desc: 'theProvidedPasswordsDoNotMatch',
    );
  }

  String get termsAndConditionsMustBeAccepted {
    return Intl.message(
      'Terms and Conditions must be accepted.',
      name: 'termsAndConditionsMustBeAccepted',
      desc: 'termsAndConditionsMustBeAccepted',
    );
  }

  String get iAcceptedThe {
    return Intl.message(
      'I accept the ',
      name: 'iAcceptedThe',
      desc: 'iAcceptedThe',
    );
  }

  String get andThe {
    return Intl.message(
      'and the ',
      name: 'andThe',
      desc: 'andThe',
    );
  }

  String get privacyPolicy {
    return Intl.message(
      'Privacy Policy.',
      name: 'privacyPolicy',
      desc: 'privacyPolicy',
    );
  }

  String get termsAndConditions {
    return Intl.message(
      'Terms and Conditions ',
      name: 'termsAndConditions',
      desc: 'termsAndConditions',
    );
  }

  String get confirmPasswordCanNotBeEmpty {
    return Intl.message(
      'Confirm password can not be empty.',
      name: 'confirmPasswordCanNotBeEmpty',
      desc: 'confirmPasswordCanNotBeEmpty',
    );
  }

  String get forgotPassword {
    return Intl.message(
      'Forgot Password',
      name: 'forgotPassword',
      desc: 'forgotPassword',
    );
  }

  String get or {
    return Intl.message(
      'or',
      name: 'or',
      desc: 'or',
    );
  }

  String get signInWithGoogle {
    return Intl.message(
      'Sign in with Google',
      name: 'signInWithGoogle',
      desc: 'signInWithGoogle',
    );
  }

  String get signUpWithGoogle {
    return Intl.message(
      'Sign up with Google',
      name: 'signUpWithGoogle',
      desc: 'signUpWithGoogle',
    );
  }

  String get signInWithApple {
    return Intl.message(
      'Sign in with Apple',
      name: 'signInWithApple',
      desc: 'signInWithApple',
    );
  }

  String get signUpWithApple {
    return Intl.message(
      'Sign up with Apple',
      name: 'signUpWithApple',
      desc: 'signUpWithApple',
    );
  }

  String get dontHaveAnAccount {
    return Intl.message(
      'Don\'t have an account? ',
      name: 'dontHaveAnAccount',
      desc: 'dontHaveAnAccount',
    );
  }

  String get login {
    return Intl.message(
      'Log In',
      name: 'login',
      desc: 'login',
    );
  }

  String get signUp {
    return Intl.message(
      'Sign Up',
      name: 'signUp',
      desc: 'signUp',
    );
  }

  String get create {
    return Intl.message(
      'Create',
      name: 'create',
      desc: 'create',
    );
  }

  String get createNewAccount {
    return Intl.message(
      'Create New Organization',
      name: 'createNewAccount',
      desc: 'createNewAccount',
    );
  }

  String get author {
    return Intl.message(
      'Author',
      name: 'author',
      desc: 'author',
    );
  }

  String get playerName {
    return Intl.message(
      'Player Name',
      name: 'playerName',
      desc: 'playerName',
    );
  }

  String get advanced {
    return Intl.message(
      'Advanced',
      name: 'advanced',
      desc: 'advanced',
    );
  }

  String get newAccount {
    return Intl.message(
      'New Organization',
      name: 'newAccount',
      desc: 'newAccount',
    );
  }

  String get pleaseEnterName {
    return Intl.message(
      'Please enter name',
      name: 'pleaseEnterName',
      desc: 'pleaseEnterName',
    );
  }

  String get nameSurname {
    return Intl.message(
      'Name Surname',
      name: 'nameSurname',
      desc: 'nameSurname',
    );
  }

  String get passwordAgain {
    return Intl.message(
      'Password Again',
      name: 'passwordAgain',
      desc: 'passwordAgain',
    );
  }

  String get passwordDidNotMatch {
    return Intl.message(
      'Passoword did not match',
      name: 'passwordDidNotMatch',
      desc: 'passwordDidNotMatch',
    );
  }

  String get finish {
    return Intl.message(
      'Finish',
      name: 'finish',
      desc: 'finish',
    );
  }

  String get backToLogin {
    return Intl.message(
      'Back To Login',
      name: 'backToLogin',
      desc: 'backToLogin',
    );
  }

  String get backToChannels {
    return Intl.message(
      'Back To Channels',
      name: 'backToChannels',
      desc: 'backToChannels',
    );
  }

  String get currentWeek {
    return Intl.message(
      'Current Week',
      name: 'currentWeek',
      desc: 'currentWeek',
    );
  }

  String get players {
    return Intl.message(
      'Players',
      name: 'players',
      desc: 'players',
    );
  }

  String get popularSlides {
    return Intl.message(
      'Popular Slides',
      name: 'popularSlides',
      desc: 'popularSlides',
    );
  }

  String get popularChannels {
    return Intl.message(
      'Popular Channels',
      name: 'popularChannels',
      desc: 'popularChannels',
    );
  }

  String get registerPlayer {
    return Intl.message(
      'Register Player',
      name: 'registerPlayer',
      desc: 'registerPlayer',
    );
  }

  String get channelComments {
    return Intl.message(
      'Channel Comments',
      name: 'channelComments',
      desc: 'channelComments',
    );
  }

  String get workspace {
    return Intl.message(
      'Workspace',
      name: 'workspace',
      desc: 'workspace',
    );
  }

  String get authorizeAccount {
    return Intl.message(
      'Authorize Account',
      name: 'authorizeAccount',
      desc: 'authorizeAccount',
    );
  }

  String get workspaceName {
    return Intl.message(
      'Workspace name',
      name: 'workspaceName',
      desc: 'workspaceName',
    );
  }

  String get editWorkspaceName {
    return Intl.message(
      'Edit workspace name',
      name: 'editWorkspaceName',
      desc: 'editWorkspaceName',
    );
  }

  String get save {
    return Intl.message(
      'Save',
      name: 'save',
      desc: 'save',
    );
  }

  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: 'cancel',
    );
  }

  String get newWorkspace {
    return Intl.message(
      'New Workspace',
      name: 'newWorkspace',
      desc: 'newWorkspace',
    );
  }

  String get email {
    return Intl.message(
      'Email',
      name: 'email',
      desc: 'email',
    );
  }

  String get displayAs {
    return Intl.message(
      'Display As',
      name: 'displayAs',
      desc: 'displayAs',
    );
  }

  String get displayType {
    return Intl.message(
      'Display Type',
      name: 'displayType',
      desc: 'displayType',
    );
  }

  String get type {
    return Intl.message(
      'Type',
      name: 'type',
      desc: 'type',
    );
  }

  String get mailAddress {
    return Intl.message(
      'Email address',
      name: 'mailAddress',
      desc: 'mailAddress',
    );
  }

  String get invite {
    return Intl.message(
      'Invite',
      name: 'invite',
      desc: 'invite',
    );
  }

  String get members {
    return Intl.message(
      'Members',
      name: 'members',
      desc: 'members',
    );
  }

  String get more {
    return Intl.message(
      'More',
      name: 'more',
      desc: 'more',
    );
  }

  String get joinedByInvitation {
    return Intl.message(
      'joined by invitation',
      name: 'joinedByInvitation',
      desc: 'joinedByInvitation',
    );
  }

  String get resend {
    return Intl.message(
      'Resend',
      name: 'resend',
      desc: 'resend',
    );
  }

  String get editFolder {
    return Intl.message(
      'Edit Folder',
      name: 'editFolder',
      desc: 'editFolder',
    );
  }

  String get subscriptionDetails {
    return Intl.message(
      'Subscription Details',
      name: 'subscriptionDetails',
      desc: 'subscriptionDetails',
    );
  }

  String get subscription {
    return Intl.message(
      'Subscription',
      name: 'Subscription',
      desc: 'Subscription',
    );
  }

  String get selectTheSubscriptionTier {
    return Intl.message(
      'Select the subscription tier',
      name: 'selectTheSubscriptionTier',
      desc: 'selectTheSubscriptionTier',
    );
  }

  String get update {
    return Intl.message(
      'Update',
      name: 'update',
      desc: 'update',
    );
  }

  String get invitations {
    return Intl.message(
      'Invitations',
      name: 'invitations',
      desc: 'invitations',
    );
  }

  String get workspaces {
    return Intl.message(
      'Workspaces',
      name: 'workspaces',
      desc: 'workspaces',
    );
  }

  String get users {
    return Intl.message(
      'Users',
      name: 'users',
      desc: 'users',
    );
  }

  String get billing {
    return Intl.message(
      'Billing',
      name: 'billing',
      desc: 'billing',
    );
  }

  String get profile {
    return Intl.message(
      'Profile',
      name: 'profile',
      desc: 'profile',
    );
  }

  String get notification {
    return Intl.message(
      'Notification',
      name: 'notification',
      desc: 'notification',
    );
  }

  String get integration {
    return Intl.message(
      'Integration',
      name: 'integration',
      desc: 'integration',
    );
  }

  String get integrations {
    return Intl.message(
      'Integrations',
      name: 'integrations',
      desc: 'integrations',
    );
  }

  String get viewProfile {
    return Intl.message(
      'View Profile',
      name: 'viewProfile',
      desc: 'viewProfile',
    );
  }

  String get name {
    return Intl.message(
      'Name',
      name: 'name',
      desc: 'name',
    );
  }

  String get surname {
    return Intl.message(
      'Surname',
      name: 'surname',
      desc: 'surname',
    );
  }

  String get phoneNumber {
    return Intl.message(
      'Phone Number',
      name: 'phoneNumber',
      desc: 'phoneNumber',
    );
  }

  String get changePassword {
    return Intl.message(
      'Change Password',
      name: 'changePassword',
      desc: 'changePassword',
    );
  }

  String get lastname {
    return Intl.message(
      'Lastname',
      name: 'lastname',
      desc: 'lastname',
    );
  }

  String get firstname {
    return Intl.message(
      'Firstname',
      name: 'firstname',
      desc: 'firstname',
    );
  }

  String get support {
    return Intl.message(
      'Support',
      name: 'support',
      desc: 'support',
    );
  }

  String get home {
    return Intl.message(
      'Home',
      name: 'home',
      desc: 'home',
    );
  }

  String get requestSupport {
    return Intl.message(
      'Request Support',
      name: 'requestSupport',
      desc: 'requestSupport',
    );
  }

  String get slideProperties {
    return Intl.message(
      'Slide Properties',
      name: 'slideProperties',
      desc: 'slideProperties',
    );
  }

  String get supportType {
    return Intl.message(
      'Support Type',
      name: 'supportType',
      desc: 'supportType',
    );
  }

  String get comments {
    return Intl.message(
      'Comments',
      name: 'comments',
      desc: 'comments',
    );
  }

  String get supportRequestHistory {
    return Intl.message(
      'Support Request History',
      name: 'supportRequestHistory',
      desc: 'supportRequestHistory',
    );
  }

  String get reportBug {
    return Intl.message(
      'Report Bug',
      name: 'reportBug',
      desc: 'reportBug',
    );
  }

  String get reportHelp {
    return Intl.message(
      'Report Help',
      name: 'reportHelp',
      desc: 'reportHelp',
    );
  }

  String get makeSuggestion {
    return Intl.message(
      'Make Suggestion',
      name: 'makeSuggestion',
      desc: 'makeSuggestion',
    );
  }

  String get makeAnnouncement {
    return Intl.message(
      'Make Announcement',
      name: 'makeAnnouncement',
      desc: 'makeAnnouncement',
    );
  }

  String get castAnnouncement {
    return Intl.message(
      'Cast Announcement',
      name: 'castAnnouncement',
      desc: 'castAnnouncement',
    );
  }

  String get castsDefaultToTheStartState {
    return Intl.message(
      'Casts default to the \'Start\' state.',
      name: 'castsDefaultToTheStartState',
      desc: 'castsDefaultToTheStartState',
    );
  }

  String get addNewTime {
    return Intl.message(
      'Add New Time',
      name: 'addNewTime',
      desc: 'addNewTime',
    );
  }

  String get anAnnouncementAllowsYouToSpecify {
    return Intl.message(
      'An Announcement allows you to specify when a Cast will show on your screen, instead of all the time. Think of it as a Schedule for a single Cast.',
      name: 'anAnnouncementAllowsYouToSpecify',
      desc: 'anAnnouncementAllowsYouToSpecify',
    );
  }

  String get searchContent {
    return Intl.message(
      'Search',
      name: 'searchContent',
      desc: 'searchContent',
    );
  }

  String get searchGroup {
    return Intl.message(
      'Search Group',
      name: 'searchGroup',
      desc: 'searchGroup',
    );
  }

  String get warning {
    return Intl.message(
      'Warning',
      name: 'warning',
      desc: 'warning',
    );
  }

  String get searchRecipient {
    return Intl.message(
      'Search',
      name: 'searchRecipient',
      desc: 'searchRecipient',
    );
  }

  String get folder {
    return Intl.message(
      'Folder',
      name: 'folder',
      desc: 'folder',
    );
  }

  String get select {
    return Intl.message(
      'Select',
      name: 'select',
      desc: 'select',
    );
  }

  String get noFoldersFound {
    return Intl.message(
      'No Folders found.',
      name: 'noFoldersFound',
      desc: 'noFoldersFound',
    );
  }

  String get upload {
    return Intl.message(
      'Upload',
      name: 'upload',
      desc: 'upload',
    );
  }

  String get createNew {
    return Intl.message(
      'Create New',
      name: 'createNew',
      desc: 'createNew',
    );
  }

  String get files {
    return Intl.message(
      'Files',
      name: 'files',
      desc: 'files',
    );
  }

  String get favorite {
    return Intl.message(
      'Favorite',
      name: 'favorite',
      desc: 'favorite',
    );
  }

  String get kcontinue {
    return Intl.message(
      'Continue',
      name: 'kcontinue',
      desc: 'kcontinue',
    );
  }

  String get aPasswordChangeRequestHasBeenSent {
    return Intl.message(
      'A password change request has been sent to your email.',
      name: 'aPasswordChangeRequestHasBeenSent',
      desc: 'aPasswordChangeRequestHasBeenSent',
    );
  }

  String get confirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPassword',
      desc: 'confirmPassword',
    );
  }

  String get passwordCanNotBeEmpty {
    return Intl.message(
      'Password Can Not Be Empty.',
      name: 'passwordCanNotBeEmpty',
      desc: 'passwordCanNotBeEmpty',
    );
  }

  String get aPasswordChangeRequestHasBeenFailed {
    return Intl.message(
      'A password change request has been failed, Please try later.',
      name: 'aPasswordChangeRequestHasBeenFailed',
      desc: 'aPasswordChangeRequestHasBeenFailed',
    );
  }

  String get addMember {
    return Intl.message(
      'Add member',
      name: 'addMember',
      desc: 'addMember',
    );
  }

  String get remove {
    return Intl.message(
      'Remove',
      name: 'remove',
      desc: 'remove',
    );
  }

  String get pushNotification {
    return Intl.message(
      'Push Notification',
      name: 'pushNotification',
      desc: 'pushNotification',
    );
  }

  String get createFolder {
    return Intl.message(
      'Create Folder',
      name: 'createFolder',
      desc: 'createFolder',
    );
  }

  String get folderNameCannotBeEmpty {
    return Intl.message(
      'Folder name can\'t be empty',
      name: 'folderNameCannotBeEmpty',
      desc: 'folderNameCannotBeEmpty',
    );
  }

  String get phoneNumberCannotBeEmpty {
    return Intl.message(
      'Phone Number can\'t be empty',
      name: 'phoneNumberCannotBeEmpty',
      desc: 'phoneNumberCannotBeEmpty',
    );
  }

  String get folderName {
    return Intl.message(
      'Folder name',
      name: 'folderName',
      desc: 'folderName',
    );
  }

  String get firstNameCannotBeEmpty {
    return Intl.message(
      'First name can\'t be empty',
      name: 'firstNameCannotBeEmpty',
      desc: 'firstNameCannotBeEmpty',
    );
  }

  String get lastNameCannotBeEmpty {
    return Intl.message(
      'Last name can\'t be empty',
      name: 'lastNameCannotBeEmpty',
      desc: 'lastNameCannotBeEmpty',
    );
  }

  String get lastnameCanOnlyContainvaluesFromAtoZ {
    return Intl.message(
      'Lastname Can only contain values from A to Z',
      name: 'lastnameCanOnlyContainvaluesFromAtoZ',
      desc: 'lastnameCanOnlyContainvaluesFromAtoZ',
    );
  }

  String get pleaseEnterValidPhoneNumber {
    return Intl.message(
      'Please enter valid phone number',
      name: 'pleaseEnterValidPhoneNumber',
      desc: 'pleaseEnterValidPhoneNumber',
    );
  }

  String get firstnameCanOnlyContainvaluesFromAtoZ {
    return Intl.message(
      'Firstname Can only contain values from A to Z',
      name: 'firstnameCanOnlyContainvaluesFromAtoZ',
      desc: 'firstnameCanOnlyContainvaluesFromAtoZ',
    );
  }

  String get groupNameCannotBeEmpty {
    return Intl.message(
      'Group name can\'t be empty',
      name: 'groupNameCannotBeEmpty',
      desc: 'groupNameCannotBeEmpty',
    );
  }

  String get emailNameCannotBeEmpty {
    return Intl.message(
      'Email name can\'t be empty',
      name: 'emailNameCannotBeEmpty',
      desc: 'emailNameCannotBeEmpty',
    );
  }

  String get slideNameCannotBeEmpty {
    return Intl.message(
      'Slide name can\'t be empty',
      name: 'slideNameCannotBeEmpty',
      desc: 'slideNameCannotBeEmpty',
    );
  }

  String get nameCannotBeEmpty {
    return Intl.message(
      'Name can\'t be empty',
      name: 'nameCannotBeEmpty',
      desc: 'nameCannotBeEmpty',
    );
  }

  String get tagCannotBeEmpty {
    return Intl.message(
      'Tag can\'t be empty',
      name: 'tagCannotBeEmpty',
      desc: 'tagCannotBeEmpty',
    );
  }

  String get slideDurationCannotBeEmpty {
    return Intl.message(
      'Slide duration can\'t be empty',
      name: 'slideDurationCannotBeEmpty',
      desc: 'slideDurationCannotBeEmpty',
    );
  }

  String get channelNameCannotBeEmpty {
    return Intl.message(
      'Channel name can\'t be empty',
      name: 'channelNameCannotBeEmpty',
      desc: 'channelNameCannotBeEmpty',
    );
  }

  String get content {
    return Intl.message(
      'Content',
      name: 'content',
      desc: 'content',
    );
  }

  String get download {
    return Intl.message(
      'Download',
      name: 'download',
      desc: 'download',
    );
  }

  String get delete {
    return Intl.message(
      'Delete',
      name: 'delete',
      desc: 'delete',
    );
  }

  String get deletingContent {
    return Intl.message(
      'Deleting Content',
      name: 'deletingContent',
      desc: 'deletingContent',
    );
  }

  String get confirm {
    return Intl.message(
      'Confirm',
      name: 'confirm',
      desc: 'confirm',
    );
  }

  String get settingsAndBillings {
    return Intl.message(
      'Settings And Billings',
      name: 'settingsAndBillings',
      desc: 'settingsAndBillings',
    );
  }

  String get affiliatePortal {
    return Intl.message(
      'Affiliate Portal',
      name: 'affiliatePortal',
      desc: 'affiliatePortal',
    );
  }

  String get myProfile {
    return Intl.message(
      'My Profile',
      name: 'myProfile',
      desc: 'myProfile',
    );
  }

  String get pendingInvitations {
    return Intl.message(
      'Pending Invitations(s)',
      name: 'pendingInvitations',
      desc: 'pendingInvitations',
    );
  }

  String get acceptInvitations {
    return Intl.message(
      'Accept Invitations',
      name: 'acceptInvitations',
      desc: 'acceptInvitations',
    );
  }

  String get accept {
    return Intl.message(
      'Accept',
      name: 'accept',
      desc: 'accept',
    );
  }

  String get organizationInvitations {
    return Intl.message(
      'Organization Invitations',
      name: 'organizationInvitations',
      desc: 'organizationInvitations',
    );
  }

  String get openInWebBrowser {
    return Intl.message(
      'Open in web browser',
      name: 'openInWebBrowser',
      desc: 'openInWebBrowser',
    );
  }

  String get areYouSureYouWantToDeleteThisContent {
    return Intl.message(
      'This action is irreversible. Are you sure you want to delete this content?',
      name: 'areYouSureYouWantToDeleteThisContent',
      desc: 'areYouSureYouWantToDeleteThisContent',
    );
  }

  String get invitationHasBeenDeleted {
    return Intl.message(
      'Invitation has been deleted.',
      name: 'invitationHasBeenDeleted.',
      desc: 'invitationHasBeenDeleted.',
    );
  }

  String get invitationHasntBeenDeleted {
    return Intl.message(
      'Invitation hasn\'t been deleted.',
      name: 'invitationHasntBeenDeleted',
      desc: 'invitationHasntBeenDeleted',
    );
  }

  String get invitationHasBeenResend {
    return Intl.message(
      'Invitation has been resend.',
      name: 'invitationHasBeenResend',
      desc: 'invitationHasBeenResend',
    );
  }

  String get invitationHasntBeenSend {
    return Intl.message(
      'Invitation hasn\'t been send.\nPlease try again.',
      name: 'invitationHasntBeenSend',
      desc: 'invitationHasntBeenSend',
    );
  }

  String get storageAccessHasDenied {
    return Intl.message(
      'Storage access has denied.',
      name: 'storageAccessHasDenied',
      desc: 'storageAccessHasDenied',
    );
  }

  String get pleaserSelectWorkspace {
    return Intl.message(
      'Please select workspace.',
      name: 'pleaserSelectWorkspace',
      desc: 'pleaserSelectWorkspace',
    );
  }

  String get channel {
    return Intl.message(
      'Channel',
      name: 'channel',
      desc: 'channel',
    );
  }

  String get weekly {
    return Intl.message(
      'Weekly',
      name: 'weekly',
      desc: 'weekly',
    );
  }

  String get createChannel {
    return Intl.message(
      'Create Channel',
      name: 'createChannel',
      desc: 'createChannel',
    );
  }

  String get description {
    return Intl.message(
      'Description',
      name: 'description',
      desc: 'description',
    );
  }

  String get startingTemplete {
    return Intl.message(
      'Starting Templete (Optional)',
      name: 'startingTemplete',
      desc: 'startingTemplete',
    );
  }

  String get addSlide {
    return Intl.message(
      'Add slide',
      name: 'addSlide',
      desc: 'addSlide',
    );
  }

  String get options {
    return Intl.message(
      'Options',
      name: 'options',
      desc: 'options',
    );
  }

  String get noResultsFound {
    return Intl.message(
      'No results found.',
      name: 'noResultsFound',
      desc: 'noResultsFound',
    );
  }

  String get totalTime {
    return Intl.message(
      'Total Time',
      name: 'totalTime',
      desc: 'totalTime',
    );
  }

  String get preview {
    return Intl.message(
      'Preview',
      name: 'preview',
      desc: 'preview',
    );
  }

  String get templates {
    return Intl.message(
      'Templates',
      name: 'templates',
      desc: 'templates',
    );
  }

  String get favorites {
    return Intl.message(
      'Favorites',
      name: 'favorites',
      desc: 'favorites',
    );
  }

  String get disabled {
    return Intl.message(
      'Disabled',
      name: 'disabled',
      desc: 'disabled',
    );
  }

  String get apps {
    return Intl.message(
      'Apps',
      name: 'apps',
      desc: 'apps',
    );
  }

  String get myChannelsAndSlides {
    return Intl.message(
      'My Channels & Slides',
      name: 'myChannelsAndSlides',
      desc: 'myChannelsAndSlides',
    );
  }

  String get slideFavoritesTab {
    return Intl.message(
      'Favorites',
      name: 'slideFavoritesTab',
      desc: 'slideFavoritesTab',
    );
  }

  String get expandAll {
    return Intl.message(
      'Expand All',
      name: 'expandAll',
      desc: 'expandAll',
    );
  }

  String get collapseAll {
    return Intl.message(
      'Collapse All',
      name: 'collapseAll',
      desc: 'collapseAll',
    );
  }

  String get newSlide {
    return Intl.message(
      'New Slide',
      name: 'newSlide',
      desc: 'newSlide',
    );
  }

  String get timeInSeconds {
    return Intl.message(
      'Time (Seconds)',
      name: 'timeInSeconds',
      desc: 'timeInSeconds',
    );
  }

  String get slideTags {
    return Intl.message(
      'Slide Tags',
      name: 'slideTags',
      desc: 'slideTags',
    );
  }

  String get pleaseEnterNumbersOnly {
    return Intl.message(
      'Please enter numbers only',
      name: 'pleaseEnterNumbersOnly',
      desc: 'pleaseEnterNumbersOnly',
    );
  }

  String get cannotBeEmpty {
    return Intl.message(
      'cannot be empty',
      name: 'cannotBeEmpty',
      desc: 'cannotBeEmpty',
    );
  }

  String get max2000Character {
    return Intl.message(
      'Max 2000 character',
      name: 'max2000Character ',
      desc: 'max2000Character ',
    );
  }

  String get showMe {
    return Intl.message(
      'Show Me',
      name: 'showMe ',
      desc: 'showMe ',
    );
  }

  String get itLooksLikeYouDontHaveAnyItemsInYourWorkspaces {
    return Intl.message(
      'It looks like you don\'t have any %%% in your Workspace.',
      name: 'itLooksLikeYouDontHaveAnyItemsInYourWorkspaces ',
      desc: 'itLooksLikeYouDontHaveAnyItemsInYourWorkspaces ',
    );
  }

  String get itLooksLikeYouHaventSentAnyStreamsInYourWorkspaces {
    return Intl.message(
      'It looks like you haven\'t sent any Streams to your Recipients',
      name: 'itLooksLikeYouHaventSentAnyStreamsInYourWorkspaces ',
      desc: 'itLooksLikeYouHaventSentAnyStreamsInYourWorkspaces ',
    );
  }

  String get youDontHaveAnyRecipientsInThisWorkspaceYet {
    return Intl.message(
      'You don\'t have any Recipients in this Workspace yet.',
      name: 'youDontHaveAnyRecipientsInThisWorkspaceYet ',
      desc: 'youDontHaveAnyRecipientsInThisWorkspaceYet ',
    );
  }

  String get youDontHaveAnyRecipientGroupsInThisWorkspaceYet {
    return Intl.message(
      'You don\'t have any Recipient Groups in this Workspace yet.',
      name: 'youDontHaveAnyRecipientGroupsInThisWorkspaceYet ',
      desc: 'youDontHaveAnyRecipientGroupsInThisWorkspaceYet ',
    );
  }

  String get wantSomeHelpInvitingRecipients {
    return Intl.message(
      'Want some help inviting Recipients?',
      name: 'wantSomeHelpInvitingRecipients ',
      desc: 'wantSomeHelpInvitingRecipients ',
    );
  }

  String get wantSomeHelpOrganizingRecipients {
    return Intl.message(
      'Want some help organizing your Recipients?',
      name: 'wantSomeHelpOrganizingRecipients ',
      desc: 'wantSomeHelpOrganizingRecipients ',
    );
  }

  String get wantSomeHelpSettingUpYourFirstItem {
    return Intl.message(
      'Want some help setting up your first %%%?',
      name: 'wantSomeHelpSettingUpYourFirstItem ',
      desc: 'wantSomeHelpSettingUpYourFirstItem ',
    );
  }

  String get wantSomeHelpSendingOutYourFirstStream {
    return Intl.message(
      'Want some help sending out your first Stream?',
      name: 'wantSomeHelpSendingOutYourFirstStream ',
      desc: 'wantSomeHelpSendingOutYourFirstStream ',
    );
  }

  String get timeCannotBeEmpty {
    return Intl.message(
      'Time Cannot be empty',
      name: 'timeCannotBeEmpty',
      desc: 'timeCannotBeEmpty',
    );
  }

  String get wantSomeHelpUploadingYourFiles {
    return Intl.message(
      'Want some help uploading your files?',
      name: 'wantSomeHelpUploadingYourFiles',
      desc: 'wantSomeHelpUploadingYourFiles',
    );
  }

  String get time {
    return Intl.message(
      'Time',
      name: 'time',
      desc: 'time',
    );
  }

  String get message {
    return Intl.message(
      'Message',
      name: 'message',
      desc: 'message',
    );
  }

  String get castErrors {
    return Intl.message(
      'Cast Errors',
      name: 'castErrors',
      desc: 'castErrors',
    );
  }

  String get thisStreamWillBeDeliveredToRecipientsImmediately {
    return Intl.message(
      'This Stream will be delivered to recipients immediately. Do you want to continue?',
      name: 'thisStreamWillBeDeliveredToRecipientsImmediately',
      desc: 'thisStreamWillBeDeliveredToRecipientsImmediately',
    );
  }

  String get deliverImmediately {
    return Intl.message(
      'Deliver Immediately',
      name: 'deliverImmediately',
      desc: 'deliverImmediately',
    );
  }

  String get chooseFile {
    return Intl.message(
      'Choose File',
      name: 'chooseFile',
      desc: 'chooseFile',
    );
  }

  String get createSlide {
    return Intl.message(
      'Create Slide',
      name: 'createSlide',
      desc: 'createSlide',
    );
  }

  String get edit {
    return Intl.message(
      'Edit',
      name: 'edit',
      desc: 'edit',
    );
  }

  String get slide {
    return Intl.message(
      'Slide',
      name: 'slide',
      desc: 'slide',
    );
  }

  String get tags {
    return Intl.message(
      'Tags',
      name: 'tags',
      desc: 'tags',
    );
  }

  String get search {
    return Intl.message(
      'Search',
      name: 'search',
      desc: 'search',
    );
  }

  String get plaeseSelectFile {
    return Intl.message(
      'Plaese select file',
      name: 'plaeseSelectFile',
      desc: 'plaeseSelectFile',
    );
  }

  String get duplicate {
    return Intl.message(
      'Duplicate',
      name: 'duplicate',
      desc: 'duplicate',
    );
  }

  String get schedule {
    return Intl.message(
      'Schedule',
      name: 'schedule',
      desc: 'schedule',
    );
  }

  String get schedules {
    return Intl.message(
      'Schedules',
      name: 'schedules',
      desc: 'schedules',
    );
  }

  String get channels {
    return Intl.message(
      'Channels',
      name: 'channels',
      desc: 'channels',
    );
  }

  String get date {
    return Intl.message(
      'Date',
      name: 'date',
      desc: 'date',
    );
  }

  String get hour {
    return Intl.message(
      'Hour',
      name: 'hour',
      desc: 'hour',
    );
  }

  String get minutes {
    return Intl.message(
      'Minutes',
      name: 'minutes',
      desc: 'minutes',
    );
  }

  String get slideSchedule {
    return Intl.message(
      'Slide Schedule',
      name: 'slideSchedule',
      desc: 'slideSchedule',
    );
  }

  String get endDateCantBeLessThenStartDate {
    return Intl.message(
      'End date can\'t be less than start date',
      name: 'endDateCantBeLessThenStartDate',
      desc: 'endDateCantBeLessThenStartDate',
    );
  }

  String get favoriteChannels {
    return Intl.message(
      'Favorite Channels',
      name: 'favoriteChannels',
      desc: 'favoriteChannels',
    );
  }

  String get favoriteSlides {
    return Intl.message(
      'Favorite Slides',
      name: 'favoriteSlides',
      desc: 'favoriteSlides',
    );
  }

  String get no {
    return Intl.message(
      'No',
      name: 'no',
      desc: 'no',
    );
  }

  String get deleteSlide {
    return Intl.message(
      'Delete Slide',
      name: 'deleteSlide',
      desc: 'deleteSlide',
    );
  }

  String get deleteFavorite {
    return Intl.message(
      'Delete Favorite',
      name: 'deleteFavorite',
      desc: 'deleteFavorite',
    );
  }

  String get deleteSchedule {
    return Intl.message(
      'Delete Schedule',
      name: 'deleteSchedule',
      desc: 'deleteSchedule',
    );
  }

  String get deleteRecipient {
    return Intl.message(
      'Delete Recipient',
      name: 'deleteRecipient',
      desc: 'deleteRecipient',
    );
  }

  String get deleteInvitation {
    return Intl.message(
      'Delete Invitation',
      name: 'deleteInvitation',
      desc: 'deleteInvitation',
    );
  }

  String get deleteRecipientGroup {
    return Intl.message(
      'Delete Recipient Group',
      name: 'deleteRecipientGroup',
      desc: 'deleteRecipientGroup',
    );
  }

  String get youAreAboutToDeleteYourSchedule {
    return Intl.message(
      'You are about to delete your Schedule. Do you want to confirm?',
      name: 'youAreAboutToDeleteYourSchedule',
      desc: 'youAreAboutToDeleteYourSchedule',
    );
  }

  String get youAreAboutToRemoveThisPlaylistFromYourFavorites {
    return Intl.message(
      'You are about to remove this Channel from your favorites. Do you want to confirm?',
      name: 'youAreAboutToRemoveThisPlaylistFromYourFavorites',
      desc: 'youAreAboutToRemoveThisPlaylistFromYourFavorites',
    );
  }

  String get youAreAboutToDeleteSlide {
    return Intl.message(
      'You are about to delete slide. Do you want confirm?',
      name: 'youAreAboutToDeleteSlide',
      desc: 'youAreAboutToDeleteSlide',
    );
  }

  String get youAreAboutToDeleteRecipientGroup {
    return Intl.message(
      'You are about to delete Recipient Group. Do you want confirm?',
      name: 'youAreAboutToDeleteRecipientGroup',
      desc: 'youAreAboutToDeleteRecipientGroup',
    );
  }

  String get youAreAboutToDeleteRecipient {
    return Intl.message(
      'You are about to delete Recipient. Do you want confirm?',
      name: 'youAreAboutToDeleteRecipient',
      desc: 'youAreAboutToDeleteRecipient',
    );
  }

  String get youAreAboutToDeleteInvitation {
    return Intl.message(
      'You are about to delete Invitation. Do you want confirm?',
      name: 'youAreAboutToDeleteInvitation',
      desc: 'youAreAboutToDeleteInvitation',
    );
  }

  String get noAccountsMessage {
    return Intl.message(
        "It looks like you're not a member of any Organization. Please ask your Administrator to invite you to your Organization.",
        name: 'noAccountsMessage',
        desc: 'noAccountsMessage');
  }

  String get scheduleName {
    return Intl.message(
      'Schedule name',
      name: 'scheduleName',
      desc: 'scheduleName',
    );
  }

  String get dateRange {
    return Intl.message(
      'Date Range',
      name: 'dateRange',
      desc: 'dateRange',
    );
  }

  String get assignToPlayer {
    return Intl.message(
      'Assign To Player',
      name: 'assignToPlayer',
      desc: 'assignToPlayer',
    );
  }

  String get assignPlayer {
    return Intl.message(
      'Assign Player',
      name: 'assignPlayer',
      desc: 'assignPlayer',
    );
  }

  String get assignASchedule {
    return Intl.message(
      'Assign a Schedule',
      name: 'assignASchedule',
      desc: 'assignASchedule',
    );
  }

  String get createSchedule {
    return Intl.message(
      'Create Schedule',
      name: 'createSchedule',
      desc: 'createSchedule',
    );
  }

  String get from {
    return Intl.message(
      'From',
      name: 'from',
      desc: 'from',
    );
  }

  String get to {
    return Intl.message(
      'To',
      name: 'to',
      desc: 'to',
    );
  }

  String get start {
    return Intl.message(
      'Start',
      name: 'start',
      desc: 'start',
    );
  }

  String get end {
    return Intl.message(
      'End',
      name: 'end',
      desc: 'end',
    );
  }

  String get scheduleChannel {
    return Intl.message(
      'Schedule Channel',
      name: 'scheduleChannel',
      desc: 'scheduleChannel',
    );
  }

  String get playWeekly {
    return Intl.message(
      'Play weekly',
      name: 'playWeekly',
      desc: 'playWeekly',
    );
  }

  String get weekday {
    return Intl.message(
      'Weekday',
      name: 'weekday',
      desc: 'weekday',
    );
  }

  String get assignSchedule {
    return Intl.message(
      'Assign Schedule',
      name: 'assignSchedule',
      desc: 'assignSchedule',
    );
  }

  String get selectSchedule {
    return Intl.message(
      'Select Schedule',
      name: 'selectSchedule',
      desc: 'selectSchedule',
    );
  }

  String get assign {
    return Intl.message(
      'Assign',
      name: 'assign',
      desc: 'assign',
    );
  }

  String get noSchedules {
    return Intl.message(
      'No Schedules',
      name: 'noSchedules',
      desc: 'noSchedules',
    );
  }

  String get clearSession {
    return Intl.message(
      'Clear Session',
      name: 'clearSession',
      desc: 'clearSession',
    );
  }

  String get backToPlayers {
    return Intl.message(
      'Back To Players',
      name: 'backToPlayers',
      desc: 'backToPlayers',
    );
  }

  String get player {
    return Intl.message(
      'player',
      name: 'player',
      desc: 'player',
    );
  }

  String get playerNameCantBeEmpty {
    return Intl.message(
      'player name can\'t be empty',
      name: 'playerNameCantBeEmpty',
      desc: 'playerNameCantBeEmpty',
    );
  }

  String get determineAutomatically {
    return Intl.message(
      'Determine Automatically',
      name: 'determineAutomatically',
      desc: 'determineAutomatically',
    );
  }

  String get registrationCodeCantBeEmpty {
    return Intl.message(
      'Registration code can\'t be empty',
      name: 'registrationCodeCantBeEmpty',
      desc: 'registrationCodeCantBeEmpty',
    );
  }

  String get claim {
    return Intl.message(
      'Claim',
      name: 'claim',
      desc: 'claim',
    );
  }

  String get registrationCode {
    return Intl.message(
      'Registration code ',
      name: 'registrationCode ',
      desc: 'registrationCode',
    );
  }

  String get orientation {
    return Intl.message(
      'Orientation',
      name: 'orientation',
      desc: 'orientation',
    );
  }

  String get group {
    return Intl.message(
      'Group',
      name: 'group',
      desc: 'group',
    );
  }

  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: 'notifications',
    );
  }

  String get searchPlayer {
    return Intl.message(
      'Search Player',
      name: 'searchPlayer',
      desc: 'searchPlayer',
    );
  }

  String get addImage {
    return Intl.message(
      'Add Image',
      name: 'addImage',
      desc: 'addImage',
    );
  }

  String get yes {
    return Intl.message(
      'Yes',
      name: 'yes',
      desc: 'yes',
    );
  }

  String get openVirtualPlayer {
    return Intl.message(
      'Open Virtual Player',
      name: 'openVirtualPlayer',
      desc: 'openVirtualPlayer',
    );
  }

  String get copyPlayerURL {
    return Intl.message(
      'Copy Player URL',
      name: 'copyPlayerURL',
      desc: 'copyPlayerURL',
    );
  }

  String get releaseSession {
    return Intl.message(
      'Release Session',
      name: 'releaseSession',
      desc: 'releaseSession',
    );
  }

  String get close {
    return Intl.message(
      'Close',
      name: 'close',
      desc: 'close',
    );
  }

  String get ok {
    return Intl.message(
      'OK',
      name: 'ok',
      desc: 'ok',
    );
  }

  String get emailAlreadyContainsInMembersList {
    return Intl.message(
      'email already contains in members list.',
      name: 'emailAlreadyContainsInMembersList',
      desc: 'emailAlreadyContainsInMembersList',
    );
  }

  String get youAreAboutToDeleteYourGroup {
    return Intl.message(
      'You are about to delete your Group. Do you want to confirm?',
      name: 'youAreAboutToDeleteYourGroup',
      desc: 'youAreAboutToDeleteYourGroup',
    );
  }

  String get youAreAboutToClearTheSessionOfVirtualPlayer {
    return Intl.message(
      'You are about to clear the session of this Virtual Player. The Player will stop playing its current content. Are you sure you want to continue?',
      name: 'youAreAboutToClearTheSessionOfVirtualPlayer',
      desc: 'youAreAboutToClearTheSessionOfVirtualPlayer',
    );
  }

  String get timeZone {
    return Intl.message(
      'Time Zone',
      name: 'timeZone',
      desc: 'timeZone',
    );
  }

  String get youAreAboutToDeleteYourPlayer {
    return Intl.message(
      'You are about to delete your Player. Do you want to confirm?',
      name: 'youAreAboutToDeleteYourPlayer',
      desc: 'youAreAboutToDeleteYourPlayer',
    );
  }

  String get youAreAboutToStartAllPlayersFromPlayerGroup {
    return Intl.message(
      'You are about to start all players from player group. Do you want to confirm?',
      name: 'youAreAboutToStartAllPlayersFromPlayerGroup',
      desc: 'youAreAboutToStartAllPlayersFromPlayerGroup',
    );
  }

  String get startPlayerGroup {
    return Intl.message(
      'Start Player Group',
      name: 'startPlayerGroup',
      desc: 'startPlayerGroup',
    );
  }

  String get stopPlayerGroup {
    return Intl.message(
      'Stop Player Group',
      name: 'stopPlayerGroup',
      desc: 'stopPlayerGroup',
    );
  }

  String get youAreAboutToStopAllPlayersFromPlayerGroup {
    return Intl.message(
      'You are about to stop all players from Player group. Do you want to confirm?',
      name: 'youAreAboutToStopAllPlayersFromPlayerGroup',
      desc: 'youAreAboutToStopAllPlayersFromPlayerGroup',
    );
  }

  String get startAllPlayers {
    return Intl.message(
      'Start All Players',
      name: 'startAllPlayers',
      desc: 'startAllPlayers',
    );
  }

  String get stopAllPlayers {
    return Intl.message(
      'Stop All Players',
      name: 'stopAllPlayers',
      desc: 'stopAllPlayers',
    );
  }

  String get groupSettings {
    return Intl.message(
      'Group Settings',
      name: 'groupSettings',
      desc: 'groupSettings',
    );
  }

  String get groups {
    return Intl.message(
      'Groups',
      name: 'groups',
      desc: 'groups',
    );
  }

  String get editPlayer {
    return Intl.message(
      'Edit Player',
      name: 'editPlayer',
      desc: 'editPlayer',
    );
  }

  String get deletePlayer {
    return Intl.message(
      'Delete Player',
      name: 'deletePlayer',
      desc: 'deletePlayer',
    );
  }

  String get deleteGroup {
    return Intl.message(
      'Delete Group',
      name: 'deleteGroup',
      desc: 'deleteGroup',
    );
  }

  String get createVirtualPlayer {
    return Intl.message(
      'Create Virtual Player',
      name: 'createVirtualPlayer',
      desc: 'createVirtualPlayer',
    );
  }

  String get virtualPlayer {
    return Intl.message(
      'Virtual Player',
      name: 'virtualPlayer',
      desc: 'virtualPlayer',
    );
  }

  String get view {
    return Intl.message(
      'View',
      name: 'view',
      desc: 'view',
    );
  }

  String get editChannel {
    return Intl.message(
      'Edit Channel',
      name: 'editChannel',
      desc: 'editChannel',
    );
  }

  String get others {
    return Intl.message(
      'Others',
      name: 'others',
      desc: 'others',
    );
  }

  String get id {
    return Intl.message(
      'Id',
      name: 'id',
      desc: 'id',
    );
  }

  String get hours {
    return Intl.message(
      'Hours',
      name: 'hours',
      desc: 'hours',
    );
  }

  String get topTenSlides {
    return Intl.message(
      'Top 10 Slides',
      name: 'topTenSlides',
      desc: 'topTenSlides',
    );
  }

  String get topTenChannels {
    return Intl.message(
      'Top 10 Channels',
      name: 'topTenChannels',
      desc: 'topTenChannels',
    );
  }

  String get newestPlayers {
    return Intl.message(
      'Newest Players',
      name: 'newestPlayers',
      desc: 'newestPlayers',
    );
  }

  String get newPlayer {
    return Intl.message(
      'New Player',
      name: 'newPlayer',
      desc: 'newPlayer',
    );
  }

  String get today {
    return Intl.message(
      'Today',
      name: 'today',
      desc: 'today',
    );
  }

  String get yesterday {
    return Intl.message(
      'Yesterday',
      name: 'yesterday',
      desc: 'yesterday',
    );
  }

  String get dayAgo {
    return Intl.message(
      'Day ago',
      name: 'dayAgo',
      desc: 'dayAgo',
    );
  }

  String get daysAgo {
    return Intl.message(
      'Days ago',
      name: 'daysAgo',
      desc: 'daysAgo',
    );
  }

  String get weekAgo {
    return Intl.message(
      'Week ago',
      name: 'weekAgo',
      desc: 'weekAgo',
    );
  }

  String get weeksAgo {
    return Intl.message(
      'Weeks ago',
      name: 'weeksAgo',
      desc: 'weeksAgo',
    );
  }

  String get mounthAgo {
    return Intl.message(
      'Mounth ago',
      name: 'mounthAgo',
      desc: 'mounthAgo',
    );
  }

  String get mounthsAgo {
    return Intl.message(
      'Mounths ago',
      name: 'mounthsAgo',
      desc: 'mounthsAgo',
    );
  }

  String get created {
    return Intl.message(
      'Created',
      name: 'created',
      desc: 'created',
    );
  }

  String get registerVirtualPlayer {
    return Intl.message(
      'Register Virtual Player',
      name: 'registerVirtualPlayer',
      desc: 'registerVirtualPlayer',
    );
  }

  String get systemMessages {
    return Intl.message(
      'System Messages',
      name: 'systemMessages',
      desc: 'systemMessages',
    );
  }

  String get tag {
    return Intl.message(
      'Tag',
      name: 'tag',
      desc: 'tag',
    );
  }

  String get logout {
    return Intl.message(
      'Logout',
      name: 'logout',
      desc: 'logout',
    );
  }

  String get virtualPlayers {
    return Intl.message(
      'Virtual Players',
      name: 'virtualPlayers',
      desc: 'virtualPlayers',
    );
  }

  String get playlistDetails {
    return Intl.message(
      'Channel Details',
      name: 'playlistDetails',
      desc: 'playlistDetails',
    );
  }

  String get searchPlayers {
    return Intl.message(
      'Search',
      name: 'searchPlayers',
      desc: 'searchPlayers',
    );
  }

  String get searchChannels {
    return Intl.message(
      'Search',
      name: 'searchChannels',
      desc: 'searchChannels',
    );
  }

  String get defaultChannel {
    return Intl.message(
      'Default Channel',
      name: 'defaultChannel',
      desc: 'defaultChannel',
    );
  }

  String get startBoldcast {
    return Intl.message(
      'Start RocketScreens',
      name: 'startBoldcast',
      desc: 'startBoldcast',
    );
  }

  String get noChannel {
    return Intl.message(
      'No Channel',
      name: 'noChannel',
      desc: 'noChannel',
    );
  }

  String get currentChannel {
    return Intl.message(
      'Current Channel',
      name: 'currentChannel',
      desc: 'currentChannel',
    );
  }

  String get aConfirmationEmailHasBeenSentToYourEmail {
    return Intl.message(
      'A confirmation email has been sent to your email. Click on the confirmation link in the email to complete your registration.',
      name: 'aConfirmationEmailHasBeenSentToYourEmail',
      desc: 'aConfirmationEmailHasBeenSentToYourEmail',
    );
  }

  String get playerURLCopied {
    return Intl.message(
      'Player URL Copied.',
      name: 'playerURLCopied',
      desc: 'playerURLCopied',
    );
  }

  String get selectTheImageSource {
    return Intl.message(
      'Select the image source',
      name: 'selectTheImageSource',
      desc: 'selectTheImageSource',
    );
  }

  String get camera {
    return Intl.message(
      'Camera',
      name: 'camera',
      desc: 'camera',
    );
  }

  String get gallery {
    return Intl.message(
      'Gallery',
      name: 'gallery',
      desc: 'gallery',
    );
  }

  String get yourGoogleAccountHasBeenDisconnected {
    return Intl.message(
      'Your Google account has been disconnected from Boldcast.',
      name: 'yourGoogleAccountHasBeenDisconnected',
      desc: 'yourGoogleAccountHasBeenDisconnected',
    );
  }

  String get yourTwitterAccountHasBeenDisconnected {
    return Intl.message(
      'Your Twitter account has been disconnected from Boldcast.',
      name: 'yourTwitterAccountHasBeenDisconnected',
      desc: 'yourTwitterAccountHasBeenDisconnected',
    );
  }

  String get yourOfficeAccountHasBeenDisconnected {
    return Intl.message(
      'Your Office account has been disconnected from Boldcast.',
      name: 'yourOfficeAccountHasBeenDisconnected',
      desc: 'yourOfficeAccountHasBeenDisconnected',
    );
  }

  String get previewChannel {
    return Intl.message(
      'Preview Channel',
      name: 'previewChannel',
      desc: 'previewChannel',
    );
  }

  String get recipienGroups {
    return Intl.message(
      'Recipient Groups',
      name: 'recipienGroups',
      desc: 'recipienGroups',
    );
  }

  String get addRecipienGroup {
    return Intl.message(
      'Add Recipient Group',
      name: 'addRecipienGroup',
      desc: 'addRecipienGroup',
    );
  }

  String get editRecipiens {
    return Intl.message(
      'Edit Recipients',
      name: 'editRecipiens',
      desc: 'editRecipiens',
    );
  }

  String get streamHistory {
    return Intl.message(
      'Stream History',
      name: 'streamHistory',
      desc: 'streamHistory',
    );
  }

  String get editRecipienGroup {
    return Intl.message(
      'Edit Recipient Group',
      name: 'editRecipienGroup',
      desc: 'editRecipienGroup',
    );
  }

  String get moveToGroup {
    return Intl.message(
      'Move To Group',
      name: 'moveToGroup',
      desc: 'moveToGroup',
    );
  }

  String get move {
    return Intl.message(
      'Move',
      name: 'move',
      desc: 'move',
    );
  }

  String get newRecipientGroup {
    return Intl.message(
      'New Recipient Group',
      name: 'newRecipientGroup',
      desc: 'newRecipientGroup',
    );
  }

  String get recipientGroups {
    return Intl.message(
      'Recipient Groups',
      name: 'recipientGroups',
      desc: 'recipientGroups',
    );
  }

  String get inviteRecipient {
    return Intl.message(
      'Invite Recipient',
      name: 'inviteRecipient',
      desc: 'inviteRecipient',
    );
  }

  String get recipient {
    return Intl.message(
      'Recipient',
      name: 'recipient',
      desc: 'recipient',
    );
  }

  String get recipients {
    return Intl.message(
      'Recipients',
      name: 'recipients',
      desc: 'recipients',
    );
  }

  String get viewRecipients {
    return Intl.message(
      'View Recipients',
      name: 'viewRecipients',
      desc: 'viewRecipients',
    );
  }

  String get viewGroups {
    return Intl.message(
      'View Groups',
      name: 'viewGroups',
      desc: 'viewGroups',
    );
  }

  String get success {
    return Intl.message(
      'Success',
      name: 'success',
      desc: 'success',
    );
  }

  String get error {
    return Intl.message(
      'Error',
      name: 'error',
      desc: 'error',
    );
  }

  String get inviteResults {
    return Intl.message(
      'Invite Results',
      name: 'inviteResults',
      desc: 'inviteResults',
    );
  }

  String get updateRecipient {
    return Intl.message(
      'Update Recipient',
      name: 'updateRecipient',
      desc: 'updateRecipient',
    );
  }

  String get removeRecipient {
    return Intl.message(
      'Remove Recipient',
      name: 'removeRecipient',
      desc: 'removeRecipient',
    );
  }

  String get addRecipient {
    return Intl.message(
      'Add Recipient',
      name: 'addRecipient',
      desc: 'addRecipient',
    );
  }

  String get newRecipient {
    return Intl.message(
      'New Recipient',
      name: 'newRecipient',
      desc: 'newRecipient',
    );
  }

  String get sendAppEmail {
    return Intl.message(
      'Send App Email',
      name: 'sendAppEmail',
      desc: 'sendAppEmail',
    );
  }

  String get sendEmail {
    return Intl.message(
      'Send Email',
      name: 'sendEmail',
      desc: 'sendEmail',
    );
  }

  String get inviteAllRecipients {
    return Intl.message(
      'Invite All Recipients',
      name: 'inviteAllRecipients',
      desc: 'inviteAllRecipients',
    );
  }

  String get sendAnEmailInvitationToAllRecipientsOfThisgroup {
    return Intl.message(
      'Send an email invitation to all recipients of this group? Recipients who have already registered will not be emailed.',
      name: 'sendAnEmailInvitationToAllRecipientsOfThisgroup',
      desc: 'sendAnEmailInvitationToAllRecipientsOfThisgroup',
    );
  }

  String get changeGroup {
    return Intl.message(
      'Change Group',
      name: 'changeGroup',
      desc: 'changeGroup',
    );
  }

  String get changeGroupMembership {
    return Intl.message(
      'Change Group Membership',
      name: 'changeGroupMembership',
      desc: 'changeGroupMembership',
    );
  }

  String get removeRecipientFromWorkspace {
    return Intl.message(
      'Remove Recipient From Workspace',
      name: 'removeRecipientFromWorkspace',
      desc: 'removeRecipientFromWorkspace',
    );
  }

  String get removeIntegrationFromWorkspace {
    return Intl.message(
      'Delete Integration',
      name: 'removeIntegrationFromWorkspace',
      desc: 'removeIntegrationFromWorkspace',
    );
  }

  String get pinnedChannel {
    return Intl.message(
      'Pinned Channel',
      name: 'pinnedChannel',
      desc: 'pinnedChannel',
    );
  }

  String get noRecipientsInThisGroup {
    return Intl.message(
      'No Recipients in this Group',
      name: 'noRecipientsInThisGroup',
      desc: 'noRecipientsInThisGroup',
    );
  }

  String get thisRecipientWillBeRemovedfromthisRecipientGroup {
    return Intl.message(
      'This Recipient will be removed from this Recipient Group. Continue?',
      name: 'thisRecipientWillBeRemovedfromthisRecipientGroup.Continue?',
      desc: 'thisRecipientWillBeRemovedfromthisRecipientGroup.Continue?',
    );
  }

  String get resendInvitation {
    return Intl.message(
      'Resend Invitation',
      name: 'resendInvitation',
      desc: 'resendInvitation',
    );
  }

  String get streams {
    return Intl.message(
      'Streams',
      name: 'streams',
      desc: 'streams',
    );
  }

  String get hideDelivered {
    return Intl.message(
      'Hide Delivered',
      name: 'hideDelivered',
      desc: 'hideDelivered',
    );
  }

  String get showAll {
    return Intl.message(
      'Show All',
      name: 'showAll',
      desc: 'showAll',
    );
  }

  String get scheduleStream {
    return Intl.message(
      'Schedule Stream',
      name: 'scheduleStream',
      desc: 'scheduleStream',
    );
  }

  String get repeatingStream {
    return Intl.message(
      'Repeating Stream',
      name: 'repeatingStream',
      desc: 'repeatingStream',
    );
  }

  String get delivered {
    return Intl.message(
      'Delivered',
      name: 'Delivered',
      desc: 'Delivered',
    );
  }

  String get scheduled {
    return Intl.message(
      'Scheduled',
      name: 'scheduled',
      desc: 'scheduled',
    );
  }

  String get repeating {
    return Intl.message(
      'Repeating',
      name: 'repeating',
      desc: 'repeating',
    );
  }

  String get streamProperties {
    return Intl.message(
      'Stream Properties',
      name: 'streamProperties',
      desc: 'streamProperties',
    );
  }

  String get defaultFields {
    return Intl.message(
      'Default Fields',
      name: 'defaultFields',
      desc: 'defaultFields',
    );
  }

  String get settings {
    return Intl.message(
      'Settings',
      name: 'settings',
      desc: 'settings',
    );
  }

  String get next {
    return Intl.message(
      'Next',
      name: 'next',
      desc: 'next',
    );
  }

  String get back {
    return Intl.message(
      'Back',
      name: 'back',
      desc: 'back',
    );
  }

  String get individualRecipients {
    return Intl.message(
      'Select Individuals',
      name: 'individualRecipients',
      desc: 'individualRecipients',
    );
  }

  String get saveAndSchedule {
    return Intl.message(
      'Save And Schedule',
      name: 'saveAndSchedule',
      desc: 'saveAndSchedule',
    );
  }

  String get deliverNow {
    return Intl.message(
      'Deliver Now',
      name: 'deliverNow',
      desc: 'deliverNow',
    );
  }

  String get alreadyDelivered {
    return Intl.message(
      'Already Delivered',
      name: 'alreadyDelivered',
      desc: 'alreadyDelivered',
    );
  }

  String get alreadyHaveAnAccount {
    return Intl.message(
      'Already have an account?  ',
      name: 'alreadyHaveAnAccount?',
      desc: 'alreadyHaveAnAccount?',
    );
  }

  String get newStream {
    return Intl.message(
      'New Stream',
      name: 'newStream',
      desc: 'newStream',
    );
  }

  String get selectATime {
    return Intl.message(
      'Select A Time',
      name: 'selectATime',
      desc: 'selectATime',
    );
  }

  String get selectADate {
    return Intl.message(
      'Select A Date',
      name: 'selectADate',
      desc: 'selectADate',
    );
  }

  String get responses {
    return Intl.message(
      'Responses',
      name: 'responses',
      desc: 'responses',
    );
  }

  String get streamResponses {
    return Intl.message(
      'Stream Responses',
      name: 'streamResponses',
      desc: 'streamResponses',
    );
  }

  String get received {
    return Intl.message(
      'Received',
      name: 'received',
      desc: 'received',
    );
  }

  String get readyToLogIn {
    return Intl.message(
      'Ready to log in? ',
      name: 'readyToLogIn',
      desc: 'readyToLogIn',
    );
  }

  String get dontRememberYourPassword {
    return Intl.message(
      'Don\'t remember your password?',
      name: 'DontRememberYourPassword',
      desc: 'DontRememberYourPassword',
    );
  }

  String get read {
    return Intl.message(
      'Read',
      name: 'read',
      desc: 'read',
    );
  }

  String get responseData {
    return Intl.message(
      'Response Data',
      name: 'responseData',
      desc: 'responseData',
    );
  }

  String get resendStream {
    return Intl.message(
      'Resend Stream',
      name: 'resendStream',
      desc: 'resendStream',
    );
  }

  String get successYourStreamHasBeenSent {
    return Intl.message(
      'Success! Your Stream has been sent!',
      name: 'successYourStreamHasBeenSent!',
      desc: 'successYourStreamHasBeenSent!',
    );
  }

  String get sendToUnread {
    return Intl.message(
      'Send To Unread',
      name: 'sendToUnread',
      desc: 'sendToUnread',
    );
  }

  String get scheduledFor {
    return Intl.message(
      'Scheduled for ',
      name: 'scheduledFor',
      desc: 'scheduledFor',
    );
  }

  String get invitationSentToEmailAddress {
    return Intl.message(
      'Invitation sent to email address. If the recipient does not receive the email, please ask them to check their Spam/Trash folder.',
      name: 'invitationSentToEmailAddress',
      desc: 'invitationSentToEmailAddress',
    );
  }

  String get invitationDelivered {
    return Intl.message(
      'Invitation Delivered',
      name: 'invitationDelivered',
      desc: 'invitationDelivered',
    );
  }

  String get resendThisStreamToAllRecipientsWhoHaveNotYetReadIt {
    return Intl.message(
      'Resend this Stream to all recipients who have not yet read it?',
      name: 'resendThisStreamToAllRecipientsWhoHaveNotYetReadIt?',
      desc: 'resendThisStreamToAllRecipientsWhoHaveNotYetReadIt?',
    );
  }

  String get forFireTVAndroidAndOtherPhysicalDevices {
    return Intl.message(
      'For Fire TV, Android, and other Physical Players.',
      name: 'forFireTVAndroidAndOtherPhysicalDevices',
      desc: 'forFireTVAndroidAndOtherPhysicalDevices',
    );
  }

  String get forWindowsAndMacDesktop {
    return Intl.message(
      'For Windows and Mac Desktop.',
      name: 'forWindowsAndMacDesktop',
      desc: 'forWindowsAndMacDesktop',
    );
  }

  String get forWebsitesIntranetsAndWebPages {
    return Intl.message(
      'For Websites, Intranets, and web pages.',
      name: 'forWebsitesIntranetsAndWebPages',
      desc: 'forWebsitesIntranetsAndWebPages',
    );
  }

  String get physicalPlayer {
    return Intl.message(
      'Physical Player',
      name: 'physicalPlayer',
      desc: 'physicalPlayer',
    );
  }

  String get webPlayer {
    return Intl.message(
      'Web Player',
      name: 'webPlayer',
      desc: 'webPlayer',
    );
  }

  String get createWebPlayer {
    return Intl.message(
      'Create Web Player',
      name: 'createWebPlayer',
      desc: 'createWebPlayer',
    );
  }

  String get ancestorDomains {
    return Intl.message(
      'Ancestor Domains (domains allowed to display the player)',
      name: 'ancestorDomains',
      desc: 'ancestorDomains',
    );
  }

  String get domain {
    return Intl.message(
      'Domain',
      name: 'domain',
      desc: 'domain',
    );
  }

  String get thisCastIsNotSupportedIntheMobileApp {
    return Intl.message(
      'This Cast is not supported in the Mobile App',
      name: 'thisCastIsNotSupportedIntheMobileApp.',
      desc: 'thisCastIsNotSupportedIntheMobileApp.',
    );
  }

  String get goToBOLDcast {
    return Intl.message(
      'Go to RocketScreens',
      name: 'goToBOLDcast.',
      desc: 'goToBOLDcast.',
    );
  }

  String get hide {
    return Intl.message(
      'Hide',
      name: 'hide',
      desc: 'hide',
    );
  }

  String get show {
    return Intl.message(
      'Show',
      name: 'show',
      desc: 'show',
    );
  }

  String get designOnCanva {
    return Intl.message("Design on Canva",
        name: "designOnCanva", desc: "designOnCanva");
  }

  String get acceptInvitation {
    return Intl.message("Join",
        name: "acceptInvitation", desc: "acceptInvitation");
  }

  String get acceptedInvitation {
    return Intl.message("Invitation has been accepted!",
        name: "acceptedInvitation", desc: "acceptedInvitation");
  }

  String get verifyEmailOne {
    return Intl.message(
        "A confirmation email has been sent to your email. Click on the confirmation link in the email to complete your registration.",
        name: "verifyEmailOne",
        desc: "verifyEmailOne");
  }

  String get verifyEmailTwo {
    return Intl.message(
        "If you don't receive an email within a few minutes, please check your spam folder or request another email to be sent using the form below.",
        name: "verifyEmailTwo",
        desc: "verifyEmailTwo");
  }

  String get verifyEmailResend {
    return Intl.message("Re-Send Verification Email",
        name: "verifyEmailResend", desc: "veryEmailResend");
  }

  String get verifyEmailContinue {
    return Intl.message("Return to Login",
        name: "verifyEmailContinue", desc: "veryEmailContinue");
  }

  String get unknownAuthError {
    return Intl.message("An unknown authentication error has occurred: ",
        name: "unknownAuthError", desc: "unknownAuthError");
  }

  String get resendEmailError {
    return Intl.message(
        "Failed to send verification email. Please contact support at support@mail.boldcast.tv.",
        name: "resendEmailError",
        desc: "resendEmailError");
  }

  String get workspaceIntegrations {
    return Intl.message("Workspace Integrations",
        name: "workspaceIntegrations", desc: "workspaceIntegrations");
  }

  String get myIntegrations {
    return Intl.message("My Integrations",
        name: "myIntegrations", desc: "myIntegrations");
  }

  String get deleteIntegration {
    return Intl.message("Delete Integration",
        name: "deleteIntegration", desc: "deleteIntegration");
  }

  String get youAreAboutToDeleteIntegration {
    return Intl.message(
      'You are about to delete this Integration. Do you want confirm?',
      name: 'youAreAboutToDeleteIntegration',
      desc: 'youAreAboutToDeleteIntegration',
    );
  }

  String get editIntegration {
    return Intl.message(
      "Edit Integration",
      name: "editIntegration",
      desc: "editIntegration",
    );
  }

  String get myWorkspaces {
    return Intl.message(
      "My Workspaces",
      name: "myWorkspaces",
      desc: "myWorkspaces",
    );
  }

  String get grafanaClientIdLabel {
    return Intl.message(
      "Grafana Username",
      name: "grafanaClientIdLabel",
      desc: "grafanaClientIdLabel",
    );
  }

  String get ssrsClientIdLabel {
    return Intl.message(
      "HTTP Basic Auth Username",
      name: "ssrsClientIdLabel",
      desc: "ssrsClientIdLabel",
    );
  }

  String get grafanaClientSecretLabel {
    return Intl.message(
      "Grafana API Key",
      name: "grafanaClientSecretLabel",
      desc: "grafanaClientSecretLabel",
    );
  }

  String get tableauClientIdLabel {
    return Intl.message(
      "Tableau PAT Name",
      name: "tableauClientIdLabel",
      desc: "tableauClientIdLabel",
    );
  }

  String get tableauClientSecretLabel {
    return Intl.message(
      "Tableau PAT Secret",
      name: "tableauClientSecretIdLabel",
      desc: "tableauClientSecretIdLabel",
    );
  }

  String get securedWebsiteClientIdLabel {
    return Intl.message(
      "HTTP Basic Auth Username",
      name: "securedWebsiteClientIdLabel",
      desc: "securedWebsiteClientIdLabel",
    );
  }

  String get securedWebsiteClientSecretLabel {
    return Intl.message(
      "HTTP Basic Auth Password",
      name: "securedWebsiteClientSecretLabel",
      desc: "securedWebsiteClientSecretLabel",
    );
  }

  String get googleMapsClientIdLabel {
    return Intl.message(
      "Google Maps API",
      name: "googleMapsClientIdLabel",
      desc: "googleMapsClientIdLabel",
    );
  }

  String get googleMapsClientSecretLabel {
    return Intl.message(
      "Google Maps API Key",
      name: "googleMapsClientSecretLabel",
      desc: "googleMapsClientSecretLabel",
    );
  }

  String get workspaceIntegrationExpirationLabel {
    return Intl.message(
      "Expires at",
      name: "workspaceIntegrationExpirationLabel",
      desc: "workspaceIntegrationExpirationLabel",
    );
  }

  String get updateIntegration {
    return Intl.message(
      "Update Integration",
      name: "updateIntegration",
      desc: "updateIntegration",
    );
  }

  String get newIntegration {
    return Intl.message(
      "New Integration",
      name: "newIntegration",
      desc: "newIntegration",
    );
  }

  String get tableauSiteName {
    return Intl.message(
      "Tableau Site Name",
      name: "tableauSiteName",
      desc: "tableauSiteName",
    );
  }

  String get updateIntegrationsMessage {
    return Intl.message(
      "Existing credentials are never displayed.",
      name: "updateIntegrationsMessage",
      desc: "updateIntegrationsMessage",
    );
  }

  String get integrationName {
    return Intl.message(
      "Integration Name",
      name: "integrationName",
      desc: "integrationName",
    );
  }

  String get googleMapsClientDomainLabel {
    return Intl.message(
      "Google Maps API",
      name: "googleMapsClientDomainLabel",
      desc: "googleMapsClientDomainLabel",
    );
  }

  String get grafanaClientDomainLabel {
    return Intl.message(
      "Grafana Site",
      name: "grafanaClientDomainLabel",
      desc: "grafanaClientDomainLabel",
    );
  }

  String get tableauClientDomainLabel {
    return Intl.message(
      "Tableau Domain",
      name: "tableauClientDomainLabel",
      desc: "tableauClientDomainLabel",
    );
  }

  String get securedWebsiteClientDomainLabel {
    return Intl.message(
      "Website URL",
      name: "securedWebsiteClientDomainLabel",
      desc: "securedWebsiteClientDomainLabel",
    );
  }

  String get grafanaConnectionName {
    return Intl.message(
      "Grafana",
      name: "grafanaConnectionName",
      desc: "grafanaConnectionName",
    );
  }

  String get awsConnectionName {
    return Intl.message(
      "AWS",
      name: "awsConnectionName",
      desc: "awsConnectionName",
    );
  }

  String get googleConnectionName {
    return Intl.message(
      "Google",
      name: "googleConnectionName",
      desc: "googleConnectionName",
    );
  }

  String get twitterConnectionName {
    return Intl.message(
      "Twitter",
      name: "twitterConnectionName",
      desc: "twitterConnectionName",
    );
  }

  String get powerbiConnectionName {
    return Intl.message(
      "Power Bi",
      name: "powerbiConnectionName",
      desc: "powerbiConnectionName",
    );
  }

  String get trelloConnectionName {
    return Intl.message(
      "Trello",
      name: "trelloConnectionName",
      desc: "trelloConnectionName",
    );
  }

  String get asanaConnectionName {
    return Intl.message(
      "Asana",
      name: "asanaConnectionName",
      desc: "asanaConnectionName",
    );
  }

  String get atlassianConnectionName {
    return Intl.message(
      "Atlassian",
      name: "atlassianConnectionName",
      desc: "atlassianConnectionName",
    );
  }

  String get slackConnectionName {
    return Intl.message(
      "Slack",
      name: "slackConnectionName",
      desc: "slackConnectionName",
    );
  }

  String get salesforceConnectionName {
    return Intl.message(
      "Salesforce",
      name: "salesforceConnectionName",
      desc: "salesforceConnectionName",
    );
  }

  String get teamsConnectionName {
    return Intl.message(
      "Teams",
      name: "teamsConnectionName",
      desc: "teamsConnectionName",
    );
  }

  String get facebookConnectionName {
    return Intl.message(
      "Facebook",
      name: "facebookConnectionName",
      desc: "facebookConnectionName",
    );
  }

  String get instagramConnectionName {
    return Intl.message(
      "Instagram",
      name: "instagramConnectionName",
      desc: "instagramConnectionName",
    );
  }

  String get ssrsConnectionName {
    return Intl.message(
      "SSRS",
      name: "ssrsConnectionName",
      desc: "ssrsConnectionName",
    );
  }

  String get microsoftConnectionName {
    return Intl.message(
      "Microsoft",
      name: "microsoftConnectionName",
      desc: "microsoftConnectionName",
    );
  }

  String get awsRegionLabel {
    return Intl.message(
      "AWS Region ",
      name: "awsRegion",
      desc: "awsRegion",
    );
  }

  String get awsAccessKeyIdLabel {
    return Intl.message(
      "AWS Access Key ID",
      name: "awsAccessKeyId",
      desc: "awsAccessKeyId",
    );
  }

  String get awsAccessKeySecretLabel {
    return Intl.message(
      "AWS Access Key Secret",
      name: "awsAccessKeySecret",
      desc: "awsAccessKeySecret",
    );
  }

  String get ssrsClientSecretLabel {
    return Intl.message(
      "HTTP Basic Auth Password",
      name: "ssrsClientSecretLabel",
      desc: "ssrsClientSecretLabel",
    );
  }

  String get tableauConnectionName {
    return Intl.message(
      "Tableau",
      name: "TableauConnectionName",
      desc: "TableauConnectionName",
    );
  }

  String get securedWebsiteConnectionName {
    return Intl.message("Secured Website",
        name: "securedWebsiteConnectionName",
        desc: "securedWebsiteConnectionName");
  }

  String get googleMapsConnectionName {
    return Intl.message("Google Maps",
        name: "googleMapsConnectionName", desc: "googleMapsConnectionName");
  }

  String get trialEndMessage {
    return Intl.message("Trial will end on",
        name: "trialEndMessage", desc: "trialEndMessage");
  }

  String get subscriptionEndMessage {
    return Intl.message("Subscription will expire on",
        name: "subscriptionEndMessage", desc: "subscriptionEndMessage");
  }

  String get trialEndMessage2 {
    return Intl.message(
        "Please ensure your Payment Details are updated to ensure there is no lapse in service!",
        name: "trialEndMessage2",
        desc: "trialEndMessage2");
  }

  String get nonActiveSubscription {
    return Intl.message(
        "This Account does not have an active Subscription. Players will not play any content.",
        name: "nonActiveSubscription",
        desc: "nonActiveSubscription");
  }

  String get revoke {
    return Intl.message(
      "Revoke",
      name: "revoke",
      desc: "revoke",
    );
  }

  String get profileDetails {
    return Intl.message(
      "Profile Details",
      name: "profileDetails",
      desc: "profileDetails",
    );
  }

  String get notificationSettings {
    return Intl.message(
      "Notification Settings",
      name: "notificationSettings",
      desc: "notificationSettings",
    );
  }

  String get permissionMessageTitle {
    return Intl.message(
      "You don't have permission to access this page",
      name: "permissionMessageTitle",
      desc: "permissionMessageTitle",
    );
  }

  String get permissionMessageSubtitle {
    return Intl.message(
      "Please contact your Administrator to grant permissions to access this page.",
      name: "permissionMessageSubtitle",
      desc: "permissionMessageSubtitle",
    );
  }

  String get markAsRead {
    return Intl.message(
      "Mark as Read",
      name: "markAsRead",
      desc: "markAsRead",
    );
  }

  String get playerStatus {
    return Intl.message(
      "Player Status",
      name: "playerStatus",
      desc: "playerStatus",
    );
  }

  String get lastSeen {
    return Intl.message(
      "Last Seen",
      name: "lastSeen",
      desc: "lastSeen",
    );
  }

  String get securityReasons {
    return Intl.message(
      "For security purposes, existing integration details are never shown.",
      name: "securityReasons",
      desc: "securityReasons",
    );
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return AppLocalizations.load(locale);
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}
