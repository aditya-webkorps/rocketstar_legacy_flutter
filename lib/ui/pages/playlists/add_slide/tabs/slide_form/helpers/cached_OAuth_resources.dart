import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/management/integrations/integrations.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';

mixin CachedOAuthResources {
  List<Map> getCachesOAuthResources({
    required Map? field,
    required Map? values,
    required SlideTypeFull? type,
  }) {
    List<Map> _multiselectItems = [];

    List<OAuthResource?> _oauthResources = [];
    Integrations _integrations = AppModel().integrations;

    switch (type?.id) {
      case 38:
        _oauthResources = _integrations
                .googleResource.googleDrivesStream.value ??
            [];
        break;
      case 51:
        _oauthResources = _integrations
                .googleResource.googleDrivesStream.value ??
            [];
        break;
      case 36:
        _oauthResources =
            _integrations.grafanaResource.dashboards.value ?? [];
        break;
      case 37:
        _oauthResources = _integrations
                .googleResource.googleDrivesStream.value ??
            [];
        break;
      case 39:
        _oauthResources = _integrations
                .googleResource.googleDrivesStream.value ??
            [];
        break;
      case 16:
        _oauthResources = _integrations
                .officeResource.officeCalendarStream.value ??
            [];
        break;
      case 17:
        _oauthResources = _integrations
                .googleResource.googleCalendarStream.value ??
            [];
        break;
      case 47:
        _oauthResources =
            _integrations.officeResource.driverStream.value ?? [];
        break;
      case 48:
        if (field?['id'] == 6) {
          _oauthResources = _integrations
                  .officeResource.siteDriverStream.value ??
              [];
        } else if (field?['id'] == 1) {
          _oauthResources =
              _integrations.officeResource.sitesStream.value ??
                  [];
        }
        break;
      case 19:
        if (field?['id'] == 5) {
          _oauthResources = _integrations
                  .powerBiResource.workspacesStream.value ??
              [];
        } else if (field?['id'] == 10) {
          if (values?[2] == '1') {
            _oauthResources = _integrations
                    .powerBiResource.reportsStream.value ??
                [];
          } else if (values?[2] == '2' || values?[2] == '3') {
            _oauthResources = _integrations
                    .powerBiResource.dashboardsStream.value ??
                [];
          }
        }
        break;
      case 17:
        _oauthResources = _integrations
                .powerBiResource.workspacesStream.value ??
            [];
        break;
      case 58:
        _oauthResources = _integrations
                .salesforceResource.dashboardsStream.value ??
            [];
        break;
      case 56:
        _oauthResources =
            _integrations.awsResource.dashboards.value ?? [];
        break;
      case 59:
        _oauthResources = _integrations
                .trelloResource.trelloBoardsStream.value ??
            [];
        break;
      case 60:
        if (field?['id'] == 2 || field?['id'] == 3) {
          _oauthResources =
              _integrations.asanaResource.asanaProjects.value ??
                  [];
        } else {
          _oauthResources =
              _integrations.asanaResource.asanaWorkspaces.value ??
                  [];
        }
        break;
      case 61:
        if (field?['id'] == 2 || field?['id'] == 3) {
          _oauthResources =
              _integrations.asanaResource.asanaProjects.value ??
                  [];
        } else {
          _oauthResources =
              _integrations.asanaResource.asanaWorkspaces.value ??
                  [];
        }
        break;
      case 62:
        if (field?['id'].toString() == '2') {
          _oauthResources = _integrations.atlassianResource
                  .atlassianDomainsStream.value ??
              [];
        } else if (field?['id'].toString() == '3') {
          _oauthResources = _integrations.atlassianResource
                  .atlassianProjectsStream.value ??
              [];
        } else if (field?['id'].toString() == '4') {
          _oauthResources = _integrations.atlassianResource
                  .atlassianStatusesStream.value ??
              [];
        } else if (field?['id'].toString() == '5') {
          _oauthResources = _integrations
                  .atlassianResource.atlassianTypesStream.value ??
              [];
        }
        break;
      case 63:
        if (field?['id'] == 1) {
          _oauthResources = _integrations.atlassianResource
                  .atlassianDomainsStream.value ??
              [];
        } else if (field?['id'] == 2) {
          _oauthResources = _integrations.atlassianResource
                  .atlassianSpacesStream.value ??
              [];
        } else if (field?['id'] == 3) {
          _oauthResources = _integrations
                  .atlassianResource.atlassianPagesStream.value ??
              [];
        }
        break;
      case 65:
        if (field?['id'] == 1) {
          _oauthResources =
              _integrations.teamsResource.teams.value ?? [];
        } else if (field?['id'] == 2) {
          _oauthResources =
              _integrations.teamsResource.teamsChannels.value ??
                  [];
        }
        break;
      case 66:
        _oauthResources = _integrations
                .slackResource.slackConversationsStream.value ??
            [];
        break;
      case 67:
        if (values?[2] == '1') {
          _oauthResources =
              _integrations.facebookResource.groups.value ?? [];
        } else if (values?[2] == '2') {
          _oauthResources =
              _integrations.facebookResource.pages.value ?? [];
        }
        break;
    }

    _oauthResources.forEach((item) {
      if (item != null)
        _multiselectItems.add({"id": item.id, "name": item.name});
    });

    return _multiselectItems;
  }
}
