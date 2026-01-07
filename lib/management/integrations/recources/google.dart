import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/subjects.dart';

class GoogleResource {
  BehaviorSubject<List<OAuthResource>> googleCalendarStream =
      BehaviorSubject<List<OAuthResource>>();
  BehaviorSubject<List<OAuthResource>> googleDrivesStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getGoogleCalendars(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .google
        .getGoogleCalendars(integrationId: integrationId);

    response.response?.forEach((_resource) {
      // Object convert to Playlist model.
      OAuthResource resource = OAuthResource.fromMap(_resource);

      // Each playlist add to playlists.
      resources.add(resource);
    });

    // Update stream.
    googleCalendarStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getGoogleDrives(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .google
        .getGoogleDrives(integrationId: integrationId);

    response.response?.forEach((_resource) {
      // Object convert to Playlist model.
      OAuthResource resource = OAuthResource.fromMap(_resource);

      // Each playlist add to playlists.
      resources.add(resource);
    });

    // Update stream.
    googleDrivesStream.sink.add(resources);

    return resources;
  }
}
