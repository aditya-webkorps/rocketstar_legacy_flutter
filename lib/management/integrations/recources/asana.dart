import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class AsanaResource {
  BehaviorSubject<List<OAuthResource>> asanaWorkspaces =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> asanaProjects =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getAsanaWorkspaces(
    int integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response =
        await BoldCastAPI().integrations.asana.getAsanaWorkspaces(
              integrationId: integrationId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    asanaWorkspaces.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAsanaProjects(
    int integrationId,
    String? workspaceId,
  ) async {
    List<OAuthResource> resources = [];

    if (workspaceId == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.asana.getAsanaProjects(
              integrationId: integrationId,
              workspaceId: workspaceId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    asanaProjects.sink.add(resources);

    return resources;
  }
}
