import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_inherited_widget.dart';
import 'package:flutter/material.dart'
    show BuildContext, Widget, MaterialPageRoute, RouteSettings;

import 'package:boldcast_v3/ui/pages/auth/auth.dart';
import 'package:boldcast_v3/ui/pages/auth/forgot_password/forgot_password.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/selected_files_inherited_widget.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/make_announcement/make_announcement.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipients.dart';
import 'package:boldcast_v3/ui/pages/streams_page/streams_page.dart';
import 'package:boldcast_v3/ui/pages/content/content_page.dart';
import 'package:boldcast_v3/ui/pages/devices/edit_device/edit_device_page.dart';
import 'package:boldcast_v3/ui/pages/home/account_settings/account_settings_page.dart';
import 'package:boldcast_v3/ui/pages/home/workspace_edit_page/workspace_edit_page.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/add_slide.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/edit_playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/preview/preview.dart';
import 'package:boldcast_v3/ui/pages/schedules/edit_schedule/edit_schedule.dart';
import 'package:boldcast_v3/ui/pages/account_setup/account_setup.dart';
import 'package:boldcast_v3/ui/pages/devices/devices_page.dart';
import 'package:boldcast_v3/ui/pages/home/home.dart';
import 'package:boldcast_v3/ui/pages/home/profile/profile.dart';
import 'package:boldcast_v3/ui/pages/playlists/playlists.dart';
import 'package:boldcast_v3/ui/pages/schedules/schedules.dart';
import 'package:boldcast_v3/ui/pages/support/support.dart';
import 'package:boldcast_v3/ui/pages/confirm_email/confirm_email.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/workspace.dart';

/// Provides the routes for app navigation.
/// Routes should be declared as static final members.
class AppRoutes {
  // Named routes
  static const home = '/home';
  static const forgotPassword = '/forgotPassword';
  static const profile = '/profile';
  static const support = '/support';
  static const schedules = '/schedules';
  static const playlists = '/channels';
  static const players = '/players';
  static const recipients = '/recipients';
  static const streams = '/streams';
  static const accountSetup = '/accountSetup';
  static const accountSettings = '/accountSettings';
  static const _deviceEdit = '/deviceEdit';
  static const _playlistEdit = '/playlistEdit';
  static const workspaceEdit = '/workspaceEdit';
  static const _scheduleEdit = '/scheduleEdit';
  static const content = '/content';
  static const _addSlide = '/addSlide';
  static const _preview = '/preview';
  static const confirmEmail = '/confirmEmail';
  static const integrations = "/integrations";
  static const auth = "/auth";

  static final Map<String, Widget Function(BuildContext)> routes = {
    AppRoutes.auth: (context) => AuthPage(),
    AppRoutes.home: (context) => HomePage(),
    AppRoutes.accountSetup: (context) => AccountSetupPage(),
    AppRoutes.profile: (context) => ProfilePage(),
    AppRoutes.support: (context) => SupportPage(),
    AppRoutes.playlists: (context) => PlaylistsPage(),
    AppRoutes.schedules: (context) => SchedulesPage(),
    AppRoutes.players: (context) => DevicesPage(),
    AppRoutes.recipients: (context) => RecipientsPage(),
    AppRoutes.streams: (context) => StreamsPage(),
    AppRoutes.confirmEmail: (context) => ConfirmEmailPage(),
    AppRoutes.integrations: (context) => IntegrationsPage(),
    AppRoutes.forgotPassword: (context) => ForgotPasswordPage(),
  };

  // Routes with parameters
  static MaterialPageRoute accountSettingsPage({required num accountId}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: accountSettings),
      builder: (BuildContext context) =>
          AccountSettingsPage(accountId: accountId),
    );
  }

  static MaterialPageRoute workspaceEditPage({required Workspace? workspace}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: workspaceEdit),
      builder: (BuildContext context) => WorkspaceEditPage(
        workspace: workspace,
      ),
    );
  }

  static MaterialPageRoute editPlaylist({
    required Playlist? playlist,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _playlistEdit),
      builder: (BuildContext context) => EditPlaylistPage(playlist: playlist),
    );
  }

  static MaterialPageRoute contentPage<T>({
    bool? selectable = false,
    bool? moveable = false,
    List<String>? fileTypes,
    List<T>? pickedAssets,
    List<AssetFolder>? pickedFolders,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: content),
      builder: (BuildContext context) => SelectedFiles(
        child: SelectedFolders(
          child: ContentPage(
            selectable: selectable ?? false,
            moveable: moveable ?? false,
            fileTypes: fileTypes,
            pickedAssets: pickedAssets,
            pickedFolders: pickedFolders,
          ),
        ),
      ),
    );
  }

  static MaterialPageRoute makeAnnouncement({required Slide slide}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: content),
      builder: (BuildContext context) => MakeAnnouncement(slide: slide),
    );
  }

  static MaterialPageRoute addSlide({required int? playlistId}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _addSlide),
      builder: (BuildContext context) => AddSlidePage(playlistId: playlistId),
    );
  }

  static MaterialPageRoute preview({
    required String url,
    required String? title,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _preview),
      builder: (BuildContext context) => PreviewPage(url: url, title: title),
    );
  }

  static MaterialPageRoute editSchedule({required Schedule? schedule}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _scheduleEdit),
      builder: (BuildContext context) => EditSchedule(schedule: schedule),
    );
  }

  static MaterialPageRoute editDevice({required Device? device}) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _deviceEdit),
      builder: (BuildContext context) => EditDevicePage(device: device),
    );
  }

  static MaterialPageRoute integrationFolder({
    required SlideTypeFull slide,
    required Map field,
    required String url,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: _deviceEdit),
      builder: (BuildContext context) => IntegrationsFolders(
        child: IntegrationFolders(
          slide: slide,
          field: field,
          url: url,
        ),
      ),
    );
  }
}
