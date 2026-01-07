import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/rxdart.dart';

class PowerBiResource {
  final BehaviorSubject<List<OAuthResource>> workspacesStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> dashboardsStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> reportsStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> tilesStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getPowerBIWorkspaces(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .powerBi
        .getPowerBIWorkspaces(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }
    workspacesStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getPowerBIDashboards(
    int? integrationId,
    String? workspaceId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response =
        await BoldCastAPI().integrations.powerBi.getPowerBIDashboards(
              integrationId: integrationId,
              workspaceId: workspaceId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }
    dashboardsStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getPowerBIReports(
    int? integrationId,
    String? workspaceId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .powerBi
        .getPowerBIReports(
            integrationId: integrationId, workspaceId: workspaceId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }
    reportsStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getPowerBITiles(
      int? integrationId, String? workspaceId, String? dashboardId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .powerBi
        .getPowerBITiles(
            integrationId: integrationId,
            workspaceId: workspaceId,
            dashboardId: dashboardId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }
    tilesStream.sink.add(resources);
    
    return resources;
  }
}
