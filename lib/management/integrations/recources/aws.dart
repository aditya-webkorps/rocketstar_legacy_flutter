import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/rxdart.dart';

class AWSResource {
  BehaviorSubject<List<OAuthResource>> dashboards =
      BehaviorSubject<List<OAuthResource>>();
  Future<List<OAuthResource>> getAWSDashboards(
    int? integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .aws
        .getAmazonQuickSightDashboards(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    dashboards.sink.add(resources);

    return resources;
  }
}
