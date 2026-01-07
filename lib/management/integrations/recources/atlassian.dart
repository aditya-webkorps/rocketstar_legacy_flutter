import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class AtlassianResource {
  BehaviorSubject<List<OAuthResource>> atlassianDomainsStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> atlassianProjectsStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> atlassianStatusesStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> atlassianTypesStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> atlassianPagesStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> atlassianSpacesStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getAtlassianDomains(
    int integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianDomains(
              integrationId: integrationId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianDomainsStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAtlassianProjects(
    int integrationId,
    String? domain,
  ) async {
    List<OAuthResource> resources = [];

    if (domain == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianProjects(
              integrationId: integrationId,
              domain: domain,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianProjectsStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAtlassianStatuses(
    int integrationId,
    String? domain,
    String? projectId,
  ) async {
    List<OAuthResource> resources = [];

    if (domain == null || projectId == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianStatuses(
              integrationId: integrationId,
              domain: domain,
              projectId: projectId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianStatusesStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAtlassianTypes(
    int integrationId,
    String? domain,
    String? projectId,
  ) async {
    List<OAuthResource> resources = [];

    if (domain == null || projectId == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianTypes(
              integrationId: integrationId,
              domain: domain,
              projectId: projectId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianTypesStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAtlassianPages(
    int integrationId,
    String? domain,
    String? spaceKey,
  ) async {
    List<OAuthResource> resources = [];

    if (domain == null || spaceKey == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianPages(
              integrationId: integrationId,
              domain: domain,
              spaceKey: spaceKey,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianPagesStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getAtlassianSpaces(
    int integrationId,
    String? domain,
  ) async {
    List<OAuthResource> resources = [];

    if (domain == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.atlassian.getAtlassianSpaces(
              integrationId: integrationId,
              domain: domain,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    atlassianSpacesStream.sink.add(resources);

    return resources;
  }
}
