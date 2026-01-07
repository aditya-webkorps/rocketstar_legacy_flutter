import 'dart:async';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/recipient/recipient_invitataion.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

import 'package:boldcast_v3/model/recipient/invitation_response.dart';
import 'package:boldcast_v3/model/recipient/recipient_brief.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Recipients {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();

  /// Object for RecipientBrief data.
  /// Key is `group_id`, value is `RecipientGroup`
  Map<int?, List<RecipientBrief?>> _recipients = {};
  Map<int?, List<RecipientBrief?>> get recipients => _recipients;

  /// List for all RecipientBrief data.
  List<RecipientBrief?> _allRecipients = [];
  List<RecipientBrief?> get allRecipients => _allRecipients;

  /// List for RecipientBrief data.
  List<RecipientBrief?> _groupRecipients = [];
  List<RecipientBrief?> get groupRecipients => _groupRecipients;

  /// List for invited Recipients data.
  List<RecipientBrief?> _invitedRecipients = [];
  List<RecipientBrief?> get invitedRecipients => _invitedRecipients;

  /// List for invited Recipients data.
  List<RecipientInvitation?> _invitationsRecipients = [];
  List<RecipientInvitation?> get invitationsRecipients =>
      _invitationsRecipients;

  RecipientBrief? _selectedRecipient;
  RecipientBrief? get selectedRecipient => _selectedRecipient;

  final BehaviorSubject<Map<int?, List<RecipientBrief?>>> recipientsStream =
      BehaviorSubject<Map<int, List<RecipientBrief?>>>();
  final BehaviorSubject<List<RecipientBrief?>> allRecipientsStream =
      BehaviorSubject<List<RecipientBrief?>>();
  final BehaviorSubject<List<RecipientBrief?>> groupsRecipientsStream =
      BehaviorSubject<List<RecipientBrief?>>();
  final BehaviorSubject<List<RecipientInvitation?>> invitationsRecipientStream =
      BehaviorSubject<List<RecipientInvitation?>>();

  ///
  /// [getGroupsRecipients] for getting groups all recipents in API.
  ///
  /// Function gets an argumenet:
  /// `String` `workspaceId`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `groupsRecipientsStream`
  /// and `groupRecipients` getter.
  ///
  /// Function returns list as type `List<RecipientBrief>`,
  ///
  Future<List<RecipientBrief?>> getGroupsRecipients({
    String? workspaceId,
  }) async {
    // Recipients.
    List<RecipientBrief?> listOfRecipients = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null)
      return listOfRecipients;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get recipients with  group id.
      UsersResponse<List> response =
          await _api.recipients.getGroupsRecipients(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((data) {
          // Object convert to RecipientBrief model.
          RecipientBrief recipientData = RecipientBrief.fromMap(data);

          // Each listOfRecipientGroup add to recipientGroup.
          listOfRecipients.add(recipientData);
        });

        // Changes recipients.
        _groupRecipients = listOfRecipients;

        // Update Stream.
        groupsRecipientsStream.sink.add(_groupRecipients);
      } else if (response.error?.message != null) {
        // Show message
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return listOfRecipients;
  }

  ///
  /// [getInvitationsRecipients] for getting invited recipents in API.
  ///
  /// Function gets an argumenet:
  /// `String` `workspaceId`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientInvitation] and update `invitationsRecipientStream`
  /// and `invitationsRecipients` getter.
  ///
  /// Function returns list as type `List<RecipientInvitation>`,
  ///
  Future<List<RecipientInvitation?>> getInvitationsRecipients({
    String? workspaceId,
  }) async {
    // Recipients.
    List<RecipientInvitation?> listOfInvitations = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null)
      return listOfInvitations;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get recipients invitationswith.
      UsersResponse<List> response = await _api.recipients
          .getRecipientsInvitations(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((data) {
          // Object convert to RecipientInvitation model.
          RecipientInvitation recipientData = RecipientInvitation.fromMap(data);

          // Each listOfRecipientGroup add to recipientGroup.
          listOfInvitations.add(recipientData);
        });

        // Changes invitations list..
        _invitationsRecipients = listOfInvitations;

        // Update Stream.
        invitationsRecipientStream.sink.add(_invitationsRecipients);
      } else if (response.error?.message != null) {
        // Show message
        Dialogs().showMessage(title: response.error!.message);
      }
    }

    return _invitationsRecipients;
  }

  ///
  /// [getRecipients] for getting groups all recipents in API.
  ///
  /// Function gets an argumenet:
  /// `String` `workspaceId`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `groupsRecipientsStream`
  /// and `groupRecipients` getter.
  ///
  /// Function returns list as type `List<RecipientBrief>`,
  ///
  Future<List<RecipientBrief>> getRecipients({
    String? workspaceId,
  }) async {
    // Recipients.
    List<RecipientBrief> listOfRecipients = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null)
      return listOfRecipients;
    workspaceId ??= currentWorkspaceId.toString();

    // If stored workspace Id is exists
    if (workspaceId.isNotEmpty) {
      // Get recipients with  group id.
      UsersResponse<List> response =
          await _api.recipients.getRecipients(workspaceId: workspaceId);

      // If response have a data.
      if (response.response != null) {
        response.response!.forEach((data) {
          // Object convert to RecipientBrief model.
          RecipientBrief recipientData = RecipientBrief.fromMap(data);

          // Each listOfRecipientGroup add to recipientGroup.
          listOfRecipients.add(recipientData);
        });

        // Changes recipients.
        _allRecipients = listOfRecipients;

        // Update Stream.
        allRecipientsStream.sink.add(_allRecipients);
      } else if (response.error?.message != null) {
        // Show message
        Dialogs().showMessage(title: response.error!.message);
      }
    }
    return listOfRecipients;
  }

  ///
  /// [getRecipients] for getting group recipents in API.
  ///
  /// Function gets an argumenet:
  /// `String` `recipientGroupId`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `recipientsStream`
  /// and `recipients` getter.
  ///
  /// Function returns list as type `List<RecipientBrief>`,
  /// where `key` is `recipient_id`, value is data model.
  ///
  Future<List<RecipientBrief>> getGroupRecipients({
    required int? recipientGroupId,
  }) async {
    // Recipients.
    List<RecipientBrief> listOfRecipients = [];

    if (recipientGroupId == null) return listOfRecipients;

    // Get recipients with  group id.
    UsersResponse<List> response = await _api.recipients
        .getRecipientsWithGroupId(recipientGroupId: recipientGroupId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((data) {
        // Object convert to RecipientBrief model.
        RecipientBrief recipientData = RecipientBrief.fromMap(data);

        // Each listOfRecipientGroup add to recipientGroup.
        listOfRecipients.add(recipientData);
      });
      _recipients[recipientGroupId] = listOfRecipients;

      recipientsStream.sink.add(_recipients);
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }

    return listOfRecipients;
  }

  ///
  /// [updateRecipient] for updating recipent.
  ///
  /// Function gets an argumenet:
  /// ` @required` `int` `recipientId`.
  /// ` @required` `int` `recipientGroupId`.
  ///  `String` `firstName`.
  ///  `String` `lastName`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `recipientsStream`
  /// and `recipients` getter.
  ///
  /// Function returns new recipent data
  /// as type `RecipientBrief`.
  ///
  Future<RecipientBrief?> updateRecipient({
    required int? recipientId,
    required List<int?> recipientGroups,
    int? oldRecipientGroupId,
    String? firstName,
    String? lastName,
  }) async {
    // Recipient object.
    RecipientBrief? _recipient;

    if (recipientId == null) return _recipient;

    // Get recipients with  group id.
    UsersResponse<Map> response = await _api.recipients.updateRecipient(
      recipientId: recipientId,
      recipientGroups: recipientGroups,
      firstName: firstName,
      lastName: lastName,
    );

    // If response have a data.
    if (response.response != null) {
      // Object convert to RecipientBrief model.
      _recipient =
          RecipientBrief.fromMap(response.response as Map<String, dynamic>);

      // Get updated recipent, and change object in local data,
      // after then update [recipientsStream].
      for (int? groupId in recipientGroups) {
        _recipients[groupId]?.removeWhere((_) => recipientId == _?.id);
        _recipients[groupId] ??= [];
        _recipients[groupId]!.add(_recipient);
      }

      // Update or insert recipients.
      int? index = _groupRecipients.indexWhere((_) => recipientId == _?.id);
      if (index >= 0) {
        _groupRecipients[index] = _recipient;
      } else {
        _groupRecipients.add(_recipient);
      }
      // Update stream.
      groupsRecipientsStream.sink.add(_groupRecipients);

      // Romeove index.
      index = null;

      // Update or insert recipients.
      index = _allRecipients.indexWhere((_) => recipientId == _?.id);
      if (index >= 0) {
        _allRecipients[index] = _recipient;
      } else {
        _allRecipients.add(_recipient);
      }
      // Update stream.
      allRecipientsStream.sink.add(_allRecipients);
      // Romeove index.
      index = null;

      if (selectedRecipient?.id == _recipient.id) {
        _selectedRecipient = _recipient;
      }
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }
    for (int? item in recipientGroups) {
      if (item != null) getGroupRecipients(recipientGroupId: item);
    }

    return _recipient;
  }

  ///
  /// [removeRecipient] for removing recipent in recipient group.
  ///
  /// Function gets an argumenet:
  /// `@required` `int` `recipientId`.
  /// `@required` `int` `recipientGroupId`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `recipientsStream`
  /// and `recipients` getter.
  ///
  /// Function returns removes status as type `bool`
  ///
  Future<bool?> removeRecipient({
    required int? recipientId,
    required int? recipientGroupId,
  }) async {
    // Recipient object.
    bool? removedSuccessfully = false;

    if (recipientId == null) return removedSuccessfully;

    // Add recipient in group.
    UsersResponse<bool> response = await _api.recipients.removeRecipient(
      recipientId: recipientId,
    );

    // If response have a data.
    if (response.response != null) {
      removedSuccessfully = response.response;
      recipients[recipientGroupId] ??= [];
      if (recipientGroupId != null) {
        for (RecipientBrief? _recipient in recipients[recipientGroupId]!) {
          if (_recipient?.id == recipientId) {
            recipients[recipientGroupId]!.remove(_recipient);
            recipientsStream.sink.add(recipients);
            break;
          }
        }
      }
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);

      getGroupRecipients(recipientGroupId: recipientGroupId);
    }

    return removedSuccessfully;
  }

  ///
  /// [addRecipient] for adding recipent in recipient group.
  ///
  /// Function gets an argumenet:
  /// ` @required` `int` `recipientGroupId`.
  /// ` @required` `String` `firstName`.
  /// ` @required` `String` `lastName`.
  /// ` @required` `String` `email`.
  ///
  /// When respone has data, function creates data model in type
  /// [RecipientBrief] and update `recipientsStream`
  /// and `recipients` getter.
  ///
  /// Function returns new recipent data
  /// as type `RecipientBrief`.
  ///
  Future<RecipientBrief?> addRecipient({
    required int? recipientGroupId,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    // Recipient object.
    RecipientBrief? _recipient;

    if (recipientGroupId == null) return _recipient;

    // Add recipient in group.
    UsersResponse<Map> response = await _api.recipients.addRecipient(
      email: email,
      recipientGroupId: recipientGroupId,
      firstName: firstName,
      lastName: lastName,
      workspaceId: AppModel().workspaces.selectedWorkspace?.id,
    );

    // If response have a data.
    if (response.response != null) {
      // Object convert to RecipientBrief model.
      _recipient =
          RecipientBrief.fromMap(response.response as Map<String, dynamic>);

      // New recipient add to list.
      _recipients[recipientGroupId] ??= [];
      _recipients[recipientGroupId]!.add(_recipient);

      // Update stream.
      recipientsStream.sink.add(_recipients);
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }

    return _recipient;
  }

  ///
  /// [inviteRecipientsToDownloadTheApp] function invite group
  /// members to download the app.
  ///
  /// Function gets an argumenet:
  /// ` @required` `int` `recipientGroupId`.
  ///
  /// Function returns List of `InvitationResponse`.
  ///
  Future<List<InvitationResponse>> inviteRecipientsToDownloadTheApp({
    int? recipientGroupId,
  }) async {
    List<InvitationResponse> invitations = [];

    if (recipientGroupId == null) return invitations;

    // Add recipient in group.
    UsersResponse<List> response =
        await _api.recipientsGroups.inviteRecipientsToDownloadTheApp(
      recipientGroupId: recipientGroupId,
    );

    // If response have a data.
    if (response.response != null) {
      for (Map item in response.response as Iterable<Map<dynamic, dynamic>>) {
        InvitationResponse invitation =
            InvitationResponse.fromMap(item as Map<String, dynamic>);
        invitations.add(invitation);
      }
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }

    return invitations;
  }

  ///
  /// [resendInvitation] function should resend invitation
  /// in selected user.
  ///
  /// Function gets an argumenet:
  /// ` @required` `int` `recipientId`.
  ///
  /// Function is void.
  ///
  Future<void> resendInvitation({
    required int? recipientId,
  }) async {
    if (recipientId == null) return;

    // Resend invitation.
    UsersResponse<bool> response =
        await _api.recipients.resendInvitation(recipientId: recipientId);

    if (response.response ?? false) {
      // Show message
      Dialogs().showMessage(
        header: AppLocalizations().invitationDelivered,
        title: AppLocalizations().invitationSentToEmailAddress,
      );
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  ///
  /// [deleteInvitation] function should delete invitation
  /// in selected user.
  ///
  /// Function gets an argumenet:
  /// `@required` `int` `recipientId`.
  ///
  /// Function is void.
  ///
  Future<void> deleteInvitation({
    required int? recipientId,
  }) async {
    if (recipientId == null) return;

    // Resend invitation.
    UsersResponse<bool> response =
        await _api.recipients.deleteInvitation(recipientId: recipientId);

    if (response.response ?? false) {
      await getInvitationsRecipients();
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  ///
  /// [sendInvitation] function should send invitation
  /// in selected user.
  ///
  /// When respons success, function should change local list
  /// and update invitation stream.
  ///
  /// Function gets an argumenet:
  /// `@required` `String` `email`.
  /// `List<int>` `email`.
  ///
  /// Function is void.
  ///
  Future<void> sendInvitation({
    String? email,
    List<int?> groups = const [],
  }) async {
    if (email == null) return;

    // Resend invitation.
    UsersResponse<Map> response = await _api.recipients.sendInvitation(
      email: email,
      groups: groups,
      workspaceId: AppModel().workspaces.selectedWorkspace!.id as int?,
    );

    if (response.response?.isNotEmpty ?? false) {
      RecipientInvitation _invitation = RecipientInvitation.fromMap(
          response.response as Map<String, dynamic>);
      _invitationsRecipients.add(_invitation);
      invitationsRecipientStream.sink.add(_invitationsRecipients);
    } else if (response.error?.message != null) {
      // Show message
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  void setRecipient({required RecipientBrief? recipient}) {
    this._selectedRecipient = recipient;
  }
}
