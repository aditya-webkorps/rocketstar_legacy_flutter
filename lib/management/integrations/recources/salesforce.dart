import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/rxdart.dart';

class SalesforceResource {
  final BehaviorSubject<List<OAuthResource>> dashboardsStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getSalesforceDashboards(
    int? integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .salesforce
        .getSalesforceDashboards(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }
    
    dashboardsStream.sink.add(resources);

    return resources;
  }
}
