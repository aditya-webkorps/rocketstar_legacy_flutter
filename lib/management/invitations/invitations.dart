import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/model/account_invitation.dart';

class Invitations {
  // The instance of BoldCastAPI.
  final BoldCastAPI _boldCastAPI = BoldCastAPI();

  Future<List<AccountInvitation?>> getInvitations({
    required num accountId,
  }) async {
    // Get invitations list.
    UsersResponse<List> response =
        await _boldCastAPI.invitation.getInvitations(accountId: accountId);

    // Invitations list.
    List<AccountInvitation?> invitations = [];

    // Id receivet data is not null/
    if (response.response != null) {
      response.response!.forEach((invitation) {
        // Parse invitation data to model.
        AccountInvitation _invitation = AccountInvitation.fromMap(invitation);

        // Add to _invitations list.
        invitations.add(_invitation);
      });
    }

    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return invitations;
  }

  Future<AccountInvitation?> inviteUsetToJoinAccount({
    required String email,
    required num accountId,
  }) async {
    AccountInvitation? invitation;
    // Send invitation.
    UsersResponse response =
        await _boldCastAPI.invitation.inviteUsetToJoinAccount(
      email: email,
      accountId: accountId,
    );

    // Id receivet data is not null/
    if (response.response != null) {
      // Parse invitation data to model.
      invitation = AccountInvitation.fromMap(response.response);
    }

    // If request have an error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return invitation;
  }

  Future resendInvitation({
    required num? invitationId,
  }) async {
    final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

    // Send invitation.
    UsersResponse<bool> response = await _boldCastAPI.invitation
        .resendInvitation(invitationId: invitationId);

    // Id receivet data is not null/
    if (response.response != null) {
      if (response.response!) {
        // Show dialog.
        Dialogs().showMessage(
          title: locals.invitationHasBeenResend,
          showWarningTitle: false,
        );
      } else {
        // Show dialog.
        Dialogs().showMessage(
          showWarningTitle: false,
          title: locals.invitationHasntBeenSend,
        );
      }
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future deleteInvitation({
    required num? invitationId,
  }) async {
    final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

    // Send invitation.
    UsersResponse<bool> response = await _boldCastAPI.invitation
        .deleteInvitation(invitationId: invitationId);

    // Id receivet data is not null/
    if (response.response != null) {
      if (response.response!) {
        // Show dialog.
        Dialogs().showMessage(title: locals.invitationHasBeenDeleted);
      } else if (response.error?.message != null) {
        // Show message.
        Dialogs().showMessage(title: response.error!.message);
      }
      return;
    }
  }

  Future<bool?> acceptInvitation({required List<int> invitations}) async {
    if (invitations.isNotEmpty) {
      List _invitations = List.generate(
        invitations.length,
        (index) => {'id': invitations[index]},
      );

      UsersResponse<bool?> response =
          await _boldCastAPI.invitation.acceptInvitation(
        identifiers: _invitations,
      );

      if (response.error?.message != null) {
        Dialogs().showMessage(title: response.error!.message);
      }

      return response.response ?? false;
    }
  }
}
