import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class TeamsResource {
  BehaviorSubject<List<OAuthResource>> teams =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> teamsChannels =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getTeams(
    int integrationId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .teams
        .getTeams(integrationId: integrationId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    teams.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getTeamsChannels(
    int integrationId,
    String? teamId,
  ) async {
    List<OAuthResource> resources = [];

    if (teamId == null) return resources;
    UsersResponse<List> response =
        await BoldCastAPI().integrations.teams.getTeamChannels(
              integrationId: integrationId,
              teamId: teamId,
            );

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (resources.isEmpty && (response.error?.message?.isNotEmpty ?? false)) {
      Dialogs().showMessage(title: response.error?.message);
    }

    teamsChannels.sink.add(resources);

    return resources;
  }
}
