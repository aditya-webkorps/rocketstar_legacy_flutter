import 'dart:async';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/base/storage_helpers.dart';
import 'package:boldcast_v3/management/integrations/client_token_integrations.dart';
import 'package:boldcast_v3/management/integrations/oauth_integrations.dart';
import 'package:boldcast_v3/management/integrations/recources/asana.dart';
import 'package:boldcast_v3/management/integrations/recources/atlassian.dart';
import 'package:boldcast_v3/management/integrations/recources/aws.dart';
import 'package:boldcast_v3/management/integrations/recources/facebook.dart';
import 'package:boldcast_v3/management/integrations/recources/google.dart';
import 'package:boldcast_v3/management/integrations/recources/grafana.dart';
import 'package:boldcast_v3/management/integrations/recources/office.dart';
import 'package:boldcast_v3/management/integrations/recources/powerBi.dart';
import 'package:boldcast_v3/management/integrations/recources/salesforce.dart';
import 'package:boldcast_v3/management/integrations/recources/slack.dart';
import 'package:boldcast_v3/management/integrations/recources/tableau.dart';
import 'package:boldcast_v3/management/integrations/recources/teams.dart';
import 'package:boldcast_v3/management/integrations/recources/trello.dart';
import 'package:boldcast_v3/model/integration_folder.dart';
import 'package:boldcast_v3/model/integration_type.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_inherited_widget.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart' show UsersResponse;
import 'package:boldcast_v3/model/workspace_integration.dart';

/// Contains actions specific for `Workspaces`.
/// `Workspaces` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Integrations {
  final BoldCastAPI _api = BoldCastAPI();
  final GoogleResource googleResource = GoogleResource();
  final PowerBiResource powerBiResource = PowerBiResource();
  final OfficeResource officeResource = OfficeResource();
  final SalesforceResource salesforceResource = SalesforceResource();
  final GrafanaResource grafanaResource = GrafanaResource();
  final AWSResource awsResource = AWSResource();
  final TrelloResource trelloResource = TrelloResource();
  final AsanaResource asanaResource = AsanaResource();
  final AtlassianResource atlassianResource = AtlassianResource();
  final TeamsResource teamsResource = TeamsResource();
  final SlackResource slackResource = SlackResource();
  final FacebookResource facebookResource = FacebookResource();
  final TableauResource tableauResource = TableauResource();

  final ClientTokenIntegrations clientTokenIntegrations =
      ClientTokenIntegrations();
  final OAuthIntegrations oAuthIntegrations = OAuthIntegrations();

  final BehaviorSubject<List<WorkspaceIntegration?>> integrationsStream =
      BehaviorSubject<List<WorkspaceIntegration?>>();
  final BehaviorSubject<List<IntegrationType?>> integrationTypesStream =
      BehaviorSubject<List<IntegrationType?>>();

  final BehaviorSubject<List<OAuthResource?>> oAuthResourcesStream =
      BehaviorSubject<List<OAuthResource?>>();

  WorkspaceIntegration? _selectedIntegration;

  bool resourseIsOAuthType(IntegrationType type) => type.form == 'oauth';

  bool resourseIsClientTokenType(IntegrationType type) =>
      type.form == 'clientCredentials';

  Future processOAuthIntegrations({required IntegrationType type}) async {
    if (resourseIsOAuthType(type))
      await oAuthIntegrations.openOAuthIntegration(type: type);
  }

  Future<List<WorkspaceIntegration?>> getWorkspaceIntegrations({
    int? workspaceId,
  }) async {
    List<WorkspaceIntegration?> integrations = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null) return integrations;
    workspaceId ??= currentWorkspaceId;

    if (workspaceId != null) {
      UsersResponse<List?> response = await _api.integrations
          .getWorkspaceIntegrations(workspaceId: workspaceId);

      response.response?.forEach(
        (_integration) =>
            integrations.add(WorkspaceIntegration.fromMap(_integration)),
      );

      if (currentWorkspaceId == workspaceId) {
        integrationsStream.sink.add([]);
        integrationsStream.sink.add(integrations);
      }
    }
    return integrations;
  }

  Future<List<IntegrationType?>> getIntegrationTypes({
    int? workspaceId,
  }) async {
    List<IntegrationType?> types = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (workspaceId == null && currentWorkspaceId == null) return types;
    workspaceId ??= currentWorkspaceId;

    if (workspaceId != null) {
      final UsersResponse response =
          await _api.integrations.getIntegrationTypes(workspaceId: workspaceId);

      response.response
          ?.forEach((_type) => types.add(IntegrationType.fromMap(_type)));

      if (currentWorkspaceId == workspaceId) {
        integrationTypesStream.sink.add([]);
        integrationTypesStream.sink.add(types);
      }
    }
    return types;
  }

  Future<List<IntegrationFolder>> getIntegrationFolders({
    required String endpoint,
    required Map<String, dynamic> parameters,
  }) async {
    List<IntegrationFolder> types = [];

    final UsersResponse response =
        await _api.integrations.getIntegrationFolders(
      endpoint: endpoint,
      parameters: parameters,
    );

    response.response?.forEach(
      (_type) => types.add(IntegrationFolder.fromMap(_type)),
    );

    return types;
  }

  Future<WorkspaceIntegration?> getWorkspaceIntegrationById({
    int? integrationId,
  }) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations
        .getWorkspaceIntegration(integrationId: integrationId);
    if (response.response != null) {
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);

      List<WorkspaceIntegration?> integrationsArray =
          integrationsStream.stream.value ?? []
            ..where((WorkspaceIntegration? _integration) {
              if (_integration!.id == integration!.id) {
                return false;
              }
              return true;
            }).toList();
      integrationsStream.sink.add(integrationsArray);
    }

    return integration;
  }

  Future<WorkspaceIntegration?> updateWorkspaceIntegration({
    int? integrationId,
    String? clientId,
    String? clientSecret,
    int? expiresAt,
  }) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response =
        await _api.integrations.updateWorkspaceIntegration(
      integrationId: integrationId,
      clientId: clientId,
      clientSecret: clientSecret,
      expiresAt: expiresAt,
    );

    if (response.response != null) {
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);

      for (int index = 0;
          index < (integrationsStream.stream.value ?? []).length;
          index++) {
        if (integrationsStream.stream.value?[index]!.id.toString() ==
            integrationId.toString()) {
          List<WorkspaceIntegration?> playlists =
              integrationsStream.stream.value ?? [];
          playlists[index] = integration;
          integrationsStream.sink.add(playlists);
          break;
        }
      }
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return integration;
  }

  Future<void> deleteWorkspaceIntegration({
    required WorkspaceIntegration integration,
  }) async {
    UsersResponse<bool> response = await _api.integrations
        .deleteWorkspaceIntegration(integrationId: integration.id);

    // If playlist was deleted.
    if (response.response!) {
      List<WorkspaceIntegration?>? _items =
          integrationsStream.stream.value ?? [];
      _items.remove(integration);
      integrationsStream.sink.add(_items);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<List<OAuthResource>> getIntegrationDetailsById({
    // int? integrationId,
    required String url,
  }) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response =
        await BoldCastAPI().integrations.getIntegrationDetailsById(url: url);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    oAuthResourcesStream.sink.add(resources);

    return resources;
  }

  void setIntegration({required WorkspaceIntegration? integration}) {
    _selectedIntegration = integration;
  }

  WorkspaceIntegration? getIntegration() {
    return _selectedIntegration;
  }
}
