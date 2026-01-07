import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class TableauResource {
  BehaviorSubject<List<OAuthResource>> tableauWorkbooksStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getTableauWorkbooks(
    int? integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .tableau
        .getTableauWorkbooks(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    tableauWorkbooksStream.sink.add(resources);

    return resources;
  }
}
