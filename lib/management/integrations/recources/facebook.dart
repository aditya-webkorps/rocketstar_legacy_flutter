import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class FacebookResource {
  BehaviorSubject<List<OAuthResource>> groups =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> pages =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getFacebookGroups(
    int? integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .facebook
        .getFacebookGroups(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }
    groups.sink.add(resources);
    return resources;
  }

  Future<List<OAuthResource>> getFacebookPages(
    int? integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .facebook
        .getFacebookPages(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    pages.sink.add(resources);

    return resources;
  }
}
