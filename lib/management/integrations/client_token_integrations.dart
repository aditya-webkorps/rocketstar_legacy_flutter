import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';

class ClientTokenIntegrations {
  final BoldCastAPI _api = BoldCastAPI();

  Future<WorkspaceIntegration?> createTableauIntegration(
    String name,
    String clientDomain,
    String clientId,
    String clientSecret,
    int expiresAt,
    int workspaceId,
    String integrationType,
  ) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations.tableau
        .createTableauIntegration(
            name: name,
            clientDomain: clientDomain,
            clientId: clientId,
            clientSecret: clientSecret,
            integrationType: integrationType,
            expiresAt: expiresAt,
            workspaceId: workspaceId);

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<WorkspaceIntegration?> createIntegrationType({
    required Map data,
    required String integrationType,
  }) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations.createIntegrationType(
      data: data,
      integrationType: integrationType,
    );

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
    return integration;
  }

  Future<WorkspaceIntegration?> updateIntegrationType({
    required Map data,
    required String integrationType,
    required int? integrationId,
  }) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations.updateIntegrationType(
      data: data,
      integrationType: integrationType,
      integrationId: integrationId,
    );

    // If response have a data.
    if (response.response != null) {
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);

      List<WorkspaceIntegration?> value = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          [];
      for (int index = 0; index < value.length; index++) {
        if (value[index]!.id.toString() == integrationId.toString()) {
          value[index] = integration;
          AppModel().integrations.integrationsStream.sink.add(value);
          break;
        }
      }
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return integration;
  }

  Future<WorkspaceIntegration?> createSSRSIntegration(
    String name,
    String clientDomain,
    String clientId,
    String clientSecret,
    int expiresAt,
    int workspaceId,
    String integrationType,
  ) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response =
        await _api.integrations.ssrs.createSSRSIntegration(
      name: name,
      clientDomain: clientDomain,
      clientId: clientId,
      clientSecret: clientSecret,
      expiresAt: expiresAt,
      workspaceId: workspaceId,
      integrationType: integrationType,
    );

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<WorkspaceIntegration?> createAwsIntegration(
    String name,
    String region,
    String clientId,
    String clientSecret,
    int expiresAt,
    int workspaceId,
    String integrationType,
  ) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map>? response = await _api.integrations.aws
        .createAwsIntegration(
            name: name,
            region: region,
            key: clientId,
            clientSecret: clientSecret,
            expiresAt: expiresAt,
            workspaceId: workspaceId,
            integrationType: integrationType);

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<WorkspaceIntegration?> createGoogleMapsIntegration(
      String name,
      String clientSecret,
      int expiresAt,
      int workspaceId,
      String integrationType) async {
    WorkspaceIntegration integration;

    UsersResponse<Map> response =
        await _api.integrations.google.createGoogleMapsIntegration(
      name: name,
      clientSecret: clientSecret,
      expiresAt: expiresAt,
      workspaceId: workspaceId,
      integrationType: integrationType,
    );

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<WorkspaceIntegration?> createGrafanaIntegration(
    String name,
    String clientDomain,
    String clientId,
    String clientSecret,
    int expiresAt,
    int workspaceId,
  ) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations.grafana
        .createGrafanaIntegration(
            name: name,
            clientDomain: clientDomain,
            clientId: clientId,
            clientSecret: clientSecret,
            expiresAt: expiresAt,
            workspaceId: workspaceId);

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<WorkspaceIntegration?> createWebsiteIntegration(
    String name,
    String clientDomain,
    String clientId,
    String clientSecret,
    int expiresAt,
    int workspaceId,
    String integrationType,
  ) async {
    WorkspaceIntegration? integration;

    UsersResponse<Map> response = await _api.integrations.secureWebsite
        .createSecureWebsiteIntegration(
            name: name,
            clientDomain: clientDomain,
            clientId: clientId,
            clientSecret: clientSecret,
            expiresAt: expiresAt,
            workspaceId: workspaceId,
            integrationType: integrationType);

    // If response have a data.
    if (response.response != null) {
      // Get ne playlist.
      integration = WorkspaceIntegration.fromMap(
          response.response as Map<String, dynamic>);
      List<WorkspaceIntegration?> _integrations = AppModel()
              .integrations
              .integrationsStream
              .stream
              .value ??
          []
        ..add(integration);

      // New playlist add to stream.
      AppModel().integrations.integrationsStream.sink.add(_integrations);
    }
    // If operation failed.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }
}
