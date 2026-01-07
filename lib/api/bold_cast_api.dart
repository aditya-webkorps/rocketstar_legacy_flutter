import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:boldcast_v3/api/notifications/notifications.dart';
import 'package:boldcast_v3/api/recipient_groups/recipient_groups.dart';
import 'package:boldcast_v3/api/recipient_groups/recipients.dart';

import 'package:boldcast_v3/api/accounts/accounts.dart';
import 'package:boldcast_v3/api/asset/assets.dart';
import 'package:boldcast_v3/api/auth/auth.dart';
import 'package:boldcast_v3/api/devices/devices.dart';
import 'package:boldcast_v3/api/devices_groups/devices_groups.dart';
import 'package:boldcast_v3/api/favorites/favorites.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/api/invitations/invitations.dart';
import 'package:boldcast_v3/api/player/player.dart';
import 'package:boldcast_v3/api/playlists/playlists.dart';
import 'package:boldcast_v3/api/reports/reports.dart';
import 'package:boldcast_v3/api/schedules/schedules.dart';
import 'package:boldcast_v3/api/slides/slides.dart';
import 'package:boldcast_v3/api/templates/templates.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/api/integrations/integrations.dart';
import 'package:boldcast_v3/api/workspaces/workspaces.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'user_requests/user_requests.dart';

/// Responsible for fetching and parsing web objects.
/// BoldCastAPI is initialized when the app starts.
/// Once the class is initialized, it's provides single instance.
class BoldCastAPI {
  // Stores the instance of API class
  static BoldCastAPI? _singleton;

  // Each resource has it own class
  // The requests should be implemented in those classes
  final Users users;
  final Auth auth;
  final Workspaces workspaces;
  final Accounts accounts;
  final Invitations invitation;
  final UserRequests userRequests;
  final Assets assets;
  final Playlists playlists;
  final Favorites favorites;
  final Templates templates;
  final Slides slides;
  final Schedules schedules;
  final Devices devices;
  final DevicesGroups devicesGroups;
  final Player player;
  final Report report;
  final RecipientsGroups recipientsGroups;
  final RecipientsAPI recipients;
  final Integrations integrations;
  final Notifications notifications;

  // Private constructor. Used only first time when class is constructed
  BoldCastAPI._internal(
      this.users,
      this.auth,
      this.workspaces,
      this.accounts,
      this.invitation,
      this.userRequests,
      this.assets,
      this.playlists,
      this.favorites,
      this.templates,
      this.slides,
      this.schedules,
      this.devices,
      this.player,
      this.devicesGroups,
      this.report,
      this.recipientsGroups,
      this.recipients,
      this.notifications,
      this.integrations);

  /// Factory constructor. Initiates and Returns singleton.
  factory BoldCastAPI() {
    // Check if instance exists
    if (_singleton == null) {
      Dio dio = Dio(
        BaseOptions(receiveTimeout: const Duration(seconds: 30), validateStatus: (_) => true),
      );
      dio.options.headers.addAll({'Authorization': ApiHeaders.authorization});
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: requestInterceptor,
          onResponse: responseInterceptor,
          onError: errorInterceptor,
        ),
      );

      http.Client client = http.Client();
      _singleton = BoldCastAPI._internal(
          Users(client: client, dio: dio),
          Auth(client: client, dio: dio),
          Workspaces(client: client, dio: dio),
          Accounts(client: client, dio: dio),
          Invitations(client: client, dio: dio),
          UserRequests(client: client, dio: dio),
          Assets(client: client, dio: dio),
          Playlists(client: client, dio: dio),
          Favorites(client: client, dio: dio),
          Templates(client: client, dio: dio),
          Slides(client: client, dio: dio),
          Schedules(client: client, dio: dio),
          Devices(client: client, dio: dio),
          Player(client: client, dio: dio),
          DevicesGroups(client: client, dio: dio),
          Report(client: client, dio: dio),
          RecipientsGroups(client: client, dio: dio),
          RecipientsAPI(client: client, dio: dio),
          Notifications(client: client, dio: dio),
          Integrations(client: client, dio: dio));
    }

    // Return the instance
    return _singleton!;
  }

  static requestInterceptor(
    RequestOptions request,
    RequestInterceptorHandler handler,
  ) {
    request.headers.addAll({'Authorization': ApiHeaders.authorization});
    return handler.next(request);
  }

  static responseInterceptor(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    debugPrint("------ DIO RESPONSE -----  ${response.requestOptions.uri}");

    return handler.next(response);
  }

  static errorInterceptor(
    DioError dioError,
    ErrorInterceptorHandler handler,
  ) {
    // debugPrint('-------------- DIO ERROR ---------------');
    // debugPrint(
    //     '${dioError.requestOptions.uri}   ${dioError.requestOptions.data}');
    // debugPrint(dioError.message);
    // debugPrint("RESPONSE |->>> ${dioError.response?.statusCode}");

    if (dioError.type == DioErrorType.receiveTimeout) {
      return Response(
        requestOptions: dioError.requestOptions,
        data: {
          'success': false,
          'message': 'You have an error with connection.'
        },
      );
    }

    if (dioError.type == DioErrorType.receiveTimeout) {
      return Response(
        requestOptions: dioError.requestOptions,
        data: {
          'success': false,
          'message': 'You have an error with connection.'
        },
      );
    }
    if (dioError.error.runtimeType == FormatException) {
      if ((dioError.error as FormatException)
          .source
          .contains("Error reading session.")) {
        AppModel().auth.logout();
      }
    }
    return handler.next(dioError);
  }
}
