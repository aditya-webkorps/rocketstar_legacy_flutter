import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/oauth_resource.dart';
import 'package:rxdart/rxdart.dart';

class OfficeResource {
  final BehaviorSubject<List<OAuthResource>> officeCalendarStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> driverStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> siteDriverStream =
      BehaviorSubject<List<OAuthResource>>();
  final BehaviorSubject<List<OAuthResource>> sitesStream =
      BehaviorSubject<List<OAuthResource>>();

  Future<List<OAuthResource>> getOfficeSiteDrives(
    int? integrationId,
    String? siteId,
  ) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .office
        .getOfficeSiteDrives(integrationId: integrationId, siteId: siteId);

    response.response?.forEach((_resource) {
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }
    siteDriverStream.sink.add(resources);
    
    return resources;
  }

  Future<List<OAuthResource>> getOfficeCalendars(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .office
        .getOfficeCalendars(integrationId: integrationId);

    response.response?.forEach((_resource) {
      // Object convert to Playlist model.
      OAuthResource resource = OAuthResource.fromMap(_resource);

      // Each playlist add to playlists.
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }

    officeCalendarStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getOfficeDrives(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .office
        .getOfficeDrives(integrationId: integrationId);

    response.response?.forEach((_resource) {
      // Object convert to Playlist model.
      OAuthResource resource = OAuthResource.fromMap(_resource);
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }

    driverStream.sink.add(resources);

    return resources;
  }

  Future<List<OAuthResource>> getOfficeSites(int? integrationId) async {
    List<OAuthResource> resources = [];

    UsersResponse<List> response = await BoldCastAPI()
        .integrations
        .office
        .getOfficeSites(integrationId: integrationId);

    response.response?.forEach((_resource) {
      // Object convert to Playlist model.
      OAuthResource resource = OAuthResource.fromMap(_resource);

      // Each playlist add to playlists.
      resources.add(resource);
    });

    if (response.error?.message?.isNotEmpty ?? false) {
      Dialogs().showMessage(title: response.error?.message);
    }

    sitesStream.sink.add(resources);

    return resources;
  }
}
