import 'package:boldcast_v3/base/base.dart';

class BoldcastUrls {
  final String _baseUrl = 'https://app.rocketscreens.com';
  final String _accountsUrl = '/api/v1/accounts/';
  final String _invitationUrl = '/api/v1/invitations/';
  final String _workspacesUrl = '/api/v1/workspaces/';
  final String _usersUrl = '/api/v1/users/';
  final String _userRequestsUrl = '/api/v1/users/requests/';
  final String _assetsFolderUrl = '/api/v1/assets/folders/';
  final String _assetsFilesUrl = '/api/v1/assets/files/';
  final String _assetsSecurityUrl = '/api/v1/assets/security/';
  final String _devicesUrl = '/api/v1/devices/';
  final String _recipientGroups = '/api/v2/recipients/groups/';
  final String _loginUrl = '/mobile/login/';
  final String _signupUrl = '/mobile/signup/';
  final String _loginSsoUrl = '/mobile/login/sso/';
  final String _passwordReset = '/mobile/password/reset/';
  final String _appleLoginUrl = '/mobile/login/social/apple/';
  final String _googleLoginUrl = '/mobile/login/social/google/';
  final String _recipientsInvitations = '/api/v2/recipients/invitations/';
  final String _recipients = '/api/v2/recipients/';
  final String _notifications = '/api/v2/notifications/';
  final String _playerDeviceUrl = '/player/device/';
  final String _schedulesUrl = '/api/v1/schedules/';
  final String _schedulesV2Url = '/api/v2/schedules/';
  final String _playlists = '/api/v1/playlists/';
  final String _slides = '/api/v1/slides/';
  final String _devicesGroupsUrl = '/api/v1/devices/groups/';
  final String _virtualRegisterUrl = '/virtual/register/';
  final String _favorites = '/api/v1/favorites/';
  final String _templates = '/api/v1/templates/';
  final String _integrations = '/api/v2/integrations/';
  final String _player = '/player/';
  final String _displayTypes = 'display/types/';
  final String _types = 'types/';
  final String _logout = '/logout/';
  final String schedules = '/schedules/';
  final String _support = '/support';
  final String _accountSetup = '/accounts/new/mobile';
  final String _messages = '/vars/messages/';
  final String oauthMobileLogin = '/mobile/login/';
  final String tutorials = 'https://www.rocketscreens.com/videos';
  final String termsAndConditions =
      'https://www.rocketscreens.com/termsandconditions';
  final String privacyPolicy = 'https://www.rocketscreens.com/privacypolicy';
  final String revoke = '/revoke/';
  final String logo = '/logo/';
  final String error = '/errors/';
  final String _token = '/login/mobile/token/';
  final String assign = '/assign/';
  final String workspaces = '/workspaces/';
  final String users = '/users/';
  final String members = '/members/';
  final String resend = '/resend/';
  final String playlist = 'playlist/';
  final String notifications = 'notifications/';
  final String recipients = 'recipients/';
  final String invite = 'invite/';
  final String shedulesPlaylistsEndpoint = '/playlists/';
  final String slide = 'slide/';
  final String records = '/records/';
  final String clear = '/clear/';
  final String security = '/security/';
  final String download = '/download/';
  final String billing = '/billing';
  final String connections = '/connections/';
  final String permissions = '/permissions/';
  final String password = 'password/';
  final String preview = 'preview/';
  final String orders = 'orders/';
  final String copy = 'copy/';
  final String tags = 'tags/';
  final String types = 'types/';
  final String accounts = '/accounts/';
  final String pushDevice = 'push/device/';
  final String deviceImage = 'image/';
  final String url = '/url/';
  final String lock = '/lock/';
  final String reports = '/reports/';
  final String timeline = '/timeline/';
  final String client = 'client/';
  final String slideReport = '/reports/popular/slides/';
  final String playlistReport = '/reports/popular/playlists/';
  final String devicesReport = '/reports/newest/devices/';
  final String timelineReport = '/reports/timeline/';
  final String virtual = 'virtual/';
  final String _channelEdit = '/channels/edit/';
  final String canvaMobile = "mobile/canva/";
  final String _userInvitations = "/api/v1/users/invitations/";
  final String _acceptInvitePath = "accept/";
  final String _resendEmailConfirmation = "/api/v1/email/verification/";
  final String _oauth = "/api/v2/oauth/";
  final String googleIntegrationPath = "google/";
  final String googleMapsIntegrationPath = "google/maps/";
  final String websiteIntegrationPath = "website/";
  final String officeIntegrationPath = "office/";
  final String powerbiIntegrationPath = "powerbi/";
  final String tableauIntegrationPath = "tableau/";
  final String awsIntegrationPath = "aws/";
  final String ssrsIntegrationPath = "ssrs/";
  final String grafanaIntegrationPath = "grafana/";
  final String trelloIntegrationPath = "trello/";
  final String salesforceIntegrationPath = "salesforce/";
  final String slackIntegrationPath = "slack/";
  final String twitterIntegrationPath = "twitter/";
  final String calendarsIntegrationPath = "calendars/";
  final String drivesIntegrationPath = "drives/";
  final String teamsIntegrationPath = "teams/";
  final String channelsIntegrationPath = "channels/";
  final String asanaIntegrationPath = "asana/";
  final String sitesIntegrationPath = "sites/";
  final String siteDrivesIntegrationPath = "sites/drives/";
  final String dashboardsIntegrationPath = "dashboards/";
  final String conversationsIntegrationPath = "conversations/";
  final String boardsIntegrationPath = "boards/";
  final String atlassianIntegrationPath = "atlassian/";
  final String workspacesIntegrationPath = "workspaces/";
  final String projectsIntegrationPath = "projects/";
  final String spacesIntegrationPath = "spaces/";
  final String reportsIntegrationPath = "reports/";
  final String tilesIntegrationPath = "tiles/";
  final String workbooksIntegrationPath = "workbooks/";
  final String playerStatusEndpoint = "/reports/devices/status/";
  final String domainsIntegrationPath = "domains/";
  final String statusesIntegrationPath = "statuses/";
  final String typesIntegrationPath = "types/";
  final String pagesIntegrationPath = "pages/";
  final String facebookIntegrationPath = "facebook/";
  final String groupsIntegrationPath = "groups/";

  get baseUrl => _baseUrl;

  get userInvitations => '$_baseUrl$_userInvitations';

  get accountsUrl => '$_baseUrl$_accountsUrl';

  get workspacesUrl => '$_baseUrl$_workspacesUrl';

  get integrationsUrl => '$_baseUrl$_integrations';

  get integrationTypesUrl => '$_baseUrl$_integrations$_types';

  get logout => '$_baseUrl$_logout';

  get invitationUrl => '$_baseUrl$_invitationUrl';

  get loginUrl => '$_baseUrl$_loginUrl';

  get signupUrl => '$_baseUrl$_signupUrl';

  get loginSsoUrl => '$_baseUrl$_loginSsoUrl';

  get usersUrl => '$_baseUrl$_usersUrl';

  get userRequestsUrl => '$_baseUrl$_userRequestsUrl';

  get playerUrl => '$_baseUrl$_player';

  get userPasswordUrl => '$_baseUrl$_usersUrl$password';

  get assetsFolderUrl => '$_baseUrl$_assetsFolderUrl';

  get assetsFilesUrl => '$_baseUrl$_assetsFilesUrl';

  get assetsSecurityUrl => '$_baseUrl$_assetsSecurityUrl';

  get addUserForPushDevice => '$_baseUrl$_usersUrl$pushDevice';

  get playlists => '$_baseUrl$_playlists';

  get favorites => '$_baseUrl$_favorites';

  get favoritePlaylist => '$_baseUrl$_favorites$playlist';

  get favoriteSlide => '$_baseUrl$_favorites$slide';

  get templates => '$_baseUrl$_templates';

  get slides => '$_baseUrl$_slides';

  get schedulesUrl => '$_baseUrl$_schedulesUrl';

  get schedulesV2Url => '$_baseUrl$_schedulesV2Url';

  get devicesUrl => '$_baseUrl$_devicesUrl';

  get playerDeviceUrl => '$_baseUrl$_playerDeviceUrl';

  get devicesGroupsUrl => '$_baseUrl$_devicesGroupsUrl';

  get virtualRegisterUrl => '$_baseUrl$_virtualRegisterUrl';

  get deviceOrders => '$_baseUrl$_devicesUrl$orders';

  get messages => '$_baseUrl$_messages';

  get accountSetup => '$_baseUrl$_accountSetup';

  get supportUrl => '$_baseUrl$_support';

  get getToken => '$_baseUrl$_token';

  get recipientGroupsUrl => '$_baseUrl$_recipientGroups';

  get recipientsInvitations => '$_baseUrl$_recipientsInvitations';

  get recipientsUrl => '$_baseUrl$_recipients';

  get notificationsUrl => '$_baseUrl$_notifications';

  get notificationsDisplayTypesUrl => '$_baseUrl$_notifications$_displayTypes';

  get notificationsTypesUrl => '$_baseUrl$_notifications$_types';

  get channelEdit => '$_baseUrl$_channelEdit';

  get acceptInvitationPath => '$_baseUrl$_invitationUrl$_acceptInvitePath';

  get resendEmailConfirmation => '$_baseUrl$_resendEmailConfirmation';

  get oauth => '$_baseUrl$_oauth';

  get appleLoginUrl => '$_baseUrl$_appleLoginUrl';

  get googleLoginUrl => '$_baseUrl$_googleLoginUrl';

  get passwordReset => '$_baseUrl$_passwordReset';

  get affiliatePortal => "https://boldcast.firstpromoter.com/";
}
