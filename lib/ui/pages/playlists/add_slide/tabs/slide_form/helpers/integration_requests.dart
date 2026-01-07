import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/to_next_field.dart';
import 'package:rxdart/rxdart.dart';

mixin IntegrationRequests {
  ///
  /// [makeFieldRequest] is checking `field` and `type` and depending
  /// on them retrives the next field's dependencies.
  ///
  /// Function gets 4 arguments:
  ///   * `required Map field`,
  ///   * `required SlideTypeFull? type`,
  ///   * `int integrationId`,
  ///   * `Map<int, String>? values = const {}` depending values
  ///
  Future<List<OAuthResource>> makeFieldRequest({
    required Map field,
    required SlideTypeFull? type,
    Map<String, String> values = const {},
  }) async {
    List<OAuthResource> oAuthResources = [];
    var integrations = AppModel().integrations;

    String? url = ToNextField()
        .getNextFieldUrl(field: field, type: type, selectedValues: values);

    if (url == null) return oAuthResources;

    oAuthResources = await integrations.getIntegrationDetailsById(url: url);

    // return oAuthResources;
    BehaviorSubject<List<OAuthResource>>? _stream;

    switch (type?.id) {
      case 38:
        _stream = integrations.googleResource.googleDrivesStream;
        break;
      case 51:
        _stream = integrations.googleResource.googleDrivesStream;
        break;
      case 54:
        _stream = integrations.tableauResource.tableauWorkbooksStream;
        break;
      case 36:
        _stream = integrations.grafanaResource.dashboards;
        break;
      case 37:
        _stream = integrations.googleResource.googleDrivesStream;
        break;
      case 39:
        _stream = integrations.googleResource.googleDrivesStream;
        break;
      case 16:
        _stream = integrations.officeResource.officeCalendarStream;
        break;
      case 17:
        _stream = integrations.googleResource.googleCalendarStream;
        break;
      case 47:
        _stream = integrations.officeResource.driverStream;
        break;
      case 48:
        if (field['id'] == 6) {
          _stream = integrations.officeResource.siteDriverStream;
        } else if (field['id'] == 1) {
          _stream = integrations.officeResource.sitesStream;
        }
        break;
      case 19:
        if (field['id'] == 5) {
          _stream = integrations.powerBiResource.workspacesStream;
        } else if (field['id'] == 10) {
          _stream = integrations.powerBiResource.dashboardsStream;
          if (field['for'].contains('report') ||
              field['for'].contains('tile')) {
            _stream = integrations.powerBiResource.reportsStream;
          }
        }
        break;
      case 17:
        _stream = integrations.powerBiResource.workspacesStream;
        break;
      case 58:
        _stream = integrations.salesforceResource.dashboardsStream;
        break;
      case 56:
        _stream = integrations.awsResource.dashboards;
        break;
      case 59:
        _stream = integrations.trelloResource.trelloBoardsStream;
        break;
      case 60:
        if (field['id'] == 2) {
          _stream = integrations.asanaResource.asanaProjects;
        } else if (field['id'] == 1) {
          _stream = integrations.asanaResource.asanaWorkspaces;
        }
        break;
      case 61:
        if (field['id'] == 2) {
          _stream = integrations.asanaResource.asanaProjects;
        } else {
          _stream = integrations.asanaResource.asanaWorkspaces;
        }
        break;
      case 62:
        if (field['id'] == 1) {
          // Get Jira Domains list.
          _stream = integrations.atlassianResource.atlassianDomainsStream;
        } else if (field['id'] == 2) {
          // Get Jira Projects list.
          _stream = integrations.atlassianResource.atlassianProjectsStream;
        } else if (field['id'] == 3) {
          // Get Jira Statuses list.
          _stream = integrations.atlassianResource.atlassianStatusesStream;
        } else if (field['id'] == 4) {
          // Get Jira Types list.
          _stream = integrations.atlassianResource.atlassianTypesStream;
        }
        break;
      case 63:
        if (field['id'] == 1) {
          // Get Confluence Domains list.
          _stream = integrations.atlassianResource.atlassianDomainsStream;
        } else if (field['id'] == 2) {
          // Get Confluence spaces list.
          _stream = integrations.atlassianResource.atlassianSpacesStream;
        } else if (field['id'] == 3) {
          // Get Confluence Pages list.
          _stream = integrations.atlassianResource.atlassianPagesStream;
        }
        break;
      case 65:
        if (field['id'] == 1) {
          // Get Teams.
          _stream = integrations.teamsResource.teams;
        } else if (field['id'] == 2) {
          // Get Teams Channels.
          _stream = integrations.teamsResource.teamsChannels;
        }
        break;
      case 66:
        // Get Slack Conversation..
        _stream = integrations.slackResource.slackConversationsStream;
        break;
      case 67:
        if (values[2] == '1') {
          // Get Facebook Groups.
          _stream = integrations.facebookResource.groups;
        } else if (values[2] == '2') {
          // Get Faceboook Pages.
          _stream = integrations.facebookResource.pages;
        }
        break;
    }

    _stream?.sink.add(oAuthResources);
    return oAuthResources;
  }
}
