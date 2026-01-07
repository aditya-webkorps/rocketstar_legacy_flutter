import 'dart:async';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/timeline_report.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/playlist_reports.dart';
import 'package:boldcast_v3/model/slides_reports.dart';
import 'package:boldcast_v3/model/system_messages.dart';
import 'package:boldcast_v3/model/device.dart';

class Reports {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();
  final BehaviorSubject<List<SlideReportModel>> slidesStream =
      BehaviorSubject<List<SlideReportModel>>();
  final BehaviorSubject<List<PlaylistReportModel>> playlistStream =
      BehaviorSubject<List<PlaylistReportModel>>();
  /*final BehaviorSubject<List<Device>> devicesStream =
      BehaviorSubject<List<Device>>();*/
  final BehaviorSubject<List<TimelineReport>> timelineStream =
      BehaviorSubject<List<TimelineReport>>();
  final BehaviorSubject<Map<int, TimelineReport>> deviceTimelineReportsStream =
      BehaviorSubject<Map<int, TimelineReport>>();
  final BehaviorSubject<List<SystemMessages>> systemMessagesStream =
      BehaviorSubject<List<SystemMessages>>();

  Future<List<SlideReportModel?>> getSlideReportsByWorkspaceId() async {
    List<SlideReportModel> slides = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (currentWorkspaceId == null) return slides;
    // If stored workspace Id is exists
    UsersResponse<List> response = await _api.report
        .getSlideReportsByWorkspaceId(workspaceId: currentWorkspaceId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_slide) {
        // SlideReportModel slide;
        slides.add(SlideReportModel.fromMap(_slide));
      });

      if (currentWorkspaceId == currentWorkspaceId) {
        try {
          List<SlideReportModel> sortedSlides = slides
            ..sort((sortedSlides1, sortedSlides2) =>
                sortedSlides2.value.compareTo(sortedSlides1.value));

          slidesStream.sink.add([]);
          slidesStream.sink.add(sortedSlides);
        } catch (e) {
          debugPrint(e.toString());
        }
      }
    }

    return slides;
  }

  Future<List<PlaylistReportModel?>> getPlaylistReportsByWorkspaceId() async {
    List<PlaylistReportModel> playlists = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (currentWorkspaceId == null) return playlists;
    // If stored workspace Id is exists

    UsersResponse<List> response = await _api.report
        .getPlaylistReportsByWorkspaceId(workspaceId: currentWorkspaceId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_playlist) {
        if (_playlist['id'] != null)
          playlists.add(PlaylistReportModel.fromMap(_playlist));
      });

      try {
        List<PlaylistReportModel> sortedPlaylists = playlists
          ..sort((sortedPlaylist1, sortedPlaylist2) =>
              sortedPlaylist2.value!.compareTo(sortedPlaylist1.value!));

        playlistStream.sink.add([]);
        playlistStream.sink.add(sortedPlaylists);
      } catch (e) {
        debugPrint(e.toString());
      }
    }

    return playlists;
  }

  Future<List<TimelineReport>> getWorkspaceTimeline() async {
    List<TimelineReport> items = [];
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (currentWorkspaceId == null) return items;

    // If stored workspace Id is exists
    final UsersResponse<List> response =
        await _api.report.getWorkspaceTimeline(workspaceId: currentWorkspaceId);

    response.response
        ?.forEach((_item) => items.add(TimelineReport.fromMap(_item)));

    timelineStream.sink.add([]);
    timelineStream.sink.add(items);

    return items;
  }

  Future<TimelineReport?> getDeviceTimeline({
    required Device? device,
  }) async {
    TimelineReport? _report;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (currentWorkspaceId == null || device?.id == null) return _report;

    // If stored workspace Id is exists
    final UsersResponse<Map?> response = await _api.report.getDeviceTimeline(
        workspaceId: currentWorkspaceId, deviceId: device!.id!);

    if (response.error == null && (response.response?.isNotEmpty ?? false)) {
      _report = TimelineReport.fromMap({
        'id': device.id,
        'name': device.deviceName,
        'timeline': response.response,
      });
      Map<int, TimelineReport> _items =
          deviceTimelineReportsStream.value ?? {};
      if (device.id != null) _items[device.id!] = _report;
      deviceTimelineReportsStream.sink.add(_items);
      // getWorkspaceTimeline();
      List<TimelineReport> allItems = timelineStream.value ?? [];

      for (TimelineReport _item in allItems) {
        if (_item.id == _report.id) {
          allItems[allItems.indexOf(_item)] = _report;
          timelineStream.sink.add(allItems);
          break;
        }
      }
    }

    return _report;
  }

/*
  Future<List<Device>> getDeviceReportsByWorkspaceId() async {
    List<Device> devices = [];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    if (currentWorkspaceId == null) return devices;

    UsersResponse<List> response = await _api.report
        .getDeviceReportsByWorkspaceId(workspaceId: currentWorkspaceId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_device) {
        devices.add(Device.fromMap(_device));
      });

      List<Device> sortedDevices = devices
        ..sort((sortedDevice1, sortedDevice2) {
          return sortedDevice2.createdTimestamp!
              .compareTo(sortedDevice1.createdTimestamp!);
        });

      devicesStream.sink.add([]);
      devicesStream.sink.add(sortedDevices);
    }

    return devices;
  }
*/

  Future<List<SystemMessages>> getSystemMessages() async {
    List<SystemMessages> messages = [];
    UsersResponse<List> response = await _api.report.getSystemMessages();

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_message) {
        messages.add(SystemMessages.fromMap(_message));
      });

      List<SystemMessages> sortedMessages = messages
        ..sort((sortedMessages1, sortedMessages2) {
          return sortedMessages2.priority!.compareTo(sortedMessages1.priority!);
        });

      systemMessagesStream.sink.add([]);
      systemMessagesStream.sink.add(sortedMessages);
    }

    return messages;
  }

  Future<List<SystemMessages?>> systemMessageMarkAsRead({
    required int messageId,
  }) async {
    UsersResponse<bool> response =
        await _api.report.systemMessageMarkAsRead(messageId: messageId);
    List<SystemMessages> sortedMessages = [];

    // If response have a data.
    if (response.response ?? false) {
      try {
        sortedMessages = AppModel()
                .reports
                .systemMessagesStream
                .value ??
            []
          ..sort((sortedMessages1, sortedMessages2) =>
              sortedMessages2.priority!.compareTo(sortedMessages1.priority!));

        for (var item in sortedMessages) {
          if (item.id == messageId) {
            item.read = true;
            break;
          }
        }
      } catch (e) {
        debugPrint('$e');
      }

      systemMessagesStream.sink.add(sortedMessages);
    }

    return sortedMessages;
  }
}
