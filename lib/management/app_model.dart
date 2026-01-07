import 'package:boldcast_v3/management/accounts/accounts.dart';
import 'package:boldcast_v3/management/asset/assets.dart';
import 'package:boldcast_v3/management/auth/auth.dart';
import 'package:boldcast_v3/management/deep_link/deep_link.dart';
import 'package:boldcast_v3/management/devices/devices.dart';
import 'package:boldcast_v3/management/devices_groups/devices_groups.dart';
import 'package:boldcast_v3/management/invitations/invitations.dart';
import 'package:boldcast_v3/management/notifications/notifications.dart';
import 'package:boldcast_v3/management/onesignal/onesignal.dart';
import 'package:boldcast_v3/management/player/player.dart';
import 'package:boldcast_v3/management/playlists/playlists.dart';
import 'package:boldcast_v3/management/recipient_groups/recipient_groups.dart';
import 'package:boldcast_v3/management/recipient_groups/recipients.dart';
import 'package:boldcast_v3/management/reports/reports.dart';
import 'package:boldcast_v3/management/schedules/schedules.dart';
import 'package:boldcast_v3/management/slide/slide.dart';
import 'package:boldcast_v3/management/templates/templates.dart';
import 'package:boldcast_v3/management/ui_functions/ui_functions.dart';
import 'package:boldcast_v3/management/user_requests/user_requests.dart';
import 'package:boldcast_v3/management/users/users.dart';
import 'package:boldcast_v3/management/workspaces/workspaces.dart';
import 'package:boldcast_v3/management/integrations/integrations.dart';

/// AppModel is responsible for managing the app state and
///  communicating with Cloud/API, DB and UI layers.
/// AppModel is based on singleton pattern to have single instance
/// accross the app.
class AppModel {
  static AppModel? _singleton;
  // Init the User actions
  final Users user = Users();
  final Auth auth = Auth();
  final Workspaces workspaces = Workspaces();
  final Accounts accounts = Accounts();
  final Invitations invitations = Invitations();
  final Integrations integrations = Integrations();
  final UserResponse userResponse = UserResponse();
  final Assets assets = Assets();
  final Onesignal onesignal = Onesignal();
  final Playlists playlist = Playlists();
  final SlideManagement slide = SlideManagement();
  final Templates templates = Templates();
  final UiFunctions ui = UiFunctions();
  final Schedules schedules = Schedules();
  final Devices devices = Devices();
  final Player player = Player();
  final DevicesGroups devicesGroups = DevicesGroups();
  final Reports reports = Reports();
  final DeepLinksHandler deepLinks = DeepLinksHandler();
  final RecipientsGroups recipientsGroups = RecipientsGroups();
  final Recipients recipients = Recipients();
  final Notifications notifications = Notifications();

  factory AppModel() {
    if (_singleton == null) {
      _singleton = AppModel._internal();
      _singleton!.deepLinks.configure();
    }
    return _singleton!;
  }

  // Private internal constructor.
  AppModel._internal();
}
