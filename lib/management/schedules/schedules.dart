import 'dart:async';

import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';

/// Contains actions specific for `Schedules`.
/// `Schedules` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class Schedules {
  // The instance of BoldCastAPI.
  final BoldCastAPI _api = BoldCastAPI();
  final BehaviorSubject<List<Schedule?>?> _schedulesStream =
      BehaviorSubject<List<Schedule?>?>();

  List<Schedule?>? get schedules => _schedules;
  static List<Schedule?>? _schedules = [];

  final BehaviorSubject<Schedule?> newScheduleData =
      BehaviorSubject<Schedule?>();

  final BehaviorSubject<Map<int, List<ScheduledPlaylist>>?>
      scheduledPlaylistsStream =
      BehaviorSubject<Map<int, List<ScheduledPlaylist>>?>();

  BehaviorSubject<List<Schedule?>?> get schedulesStream => _schedulesStream;

  /// TODO
  // _schedulesStream.stream.transform(scheduleStreamSort
  //     as StreamTransformer<List<Schedule?>, List<Schedule?>>);

  void updateStream() {
    _schedulesStream.sink.add(_schedulesStream.value);
  }

  void deleteStreamData() {
    _schedulesStream.sink.add([]);
  }

  Future<Schedule?> addSchedule() async {
    Schedule? newSchedule = newScheduleData.value;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? worksapceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);

    if (worksapceId == null) return null;

    // Add schedule.
    UsersResponse<Map> response = await _api.schedules.addSchedule(
      workspaceId: worksapceId,
      start: newSchedule?.startDate,
      end: newSchedule?.endDate,
      scheduleName: newSchedule?.scheduleName,
    );

    Schedule? _schedule;

    // If Schedule has added.
    if (response.response != null) {
      // Parse data.
      _schedule = Schedule.fromMap(response.response as Map<String, dynamic>);

      newScheduleData.sink.add(_schedule);

      List<Schedule?> _streamSchedules = [];
      _streamSchedules.addAll(_schedulesStream.value ?? []);
      _streamSchedules.add(_schedule);

      // Add to stream.
      _schedulesStream.add(_streamSchedules);
    }
    // If call has error.
    else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return _schedule;
  }

  Future<List<Schedule>> getSchedulesByWorkspaceId({
    String? workspaceId,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? currentWorkspaceId = prefs.getInt(StorageKeys.CURRENT_WORKSPACE_ID);
    List<Schedule> _schedulesList = [];
    if (workspaceId == null && currentWorkspaceId == null)
      return _schedulesList;
    workspaceId ??= currentWorkspaceId.toString();

    // Get schedules.
    UsersResponse<List> response =
        await _api.schedules.getSchedules(workspaceId: workspaceId);

    // If response have a data.
    if (response.response != null) {
      response.response!.forEach((_schedule) {
        // Map convert to Schedule object
        Schedule schedule = Schedule.fromMap(_schedule);

        // Each schedule object add to schedules list.
        _schedulesList.add(schedule);
      });

      _schedulesList
          .sort((a, b) => a.positionNumber!.compareTo(b.positionNumber!));

      // If user gets current workspace schedules, update schedules stream stream.
      if (currentWorkspaceId.toString() == workspaceId) {
        _schedulesStream.sink.add(_schedulesList);
      }
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    return _schedulesList;
  }

  void updateScheduledPlaylistsUi({
    required List<ScheduledPlaylist> playlists,
    int? scheduleId,
  }) {
    Schedule? schedule;
    late int index;

    // Get selected schedule.
    for (var item in _schedulesStream.value ?? []) {
      if (item!.id == scheduleId) {
        schedule = item;
        index = (_schedulesStream.value ?? []).indexOf(item);
        break;
      }
    }

    // Change selected schedule playlists.
    schedule = schedule!?.copyWith(scheduledPlaylists: playlists);

    // Get schedules.
    List<Schedule?> _schedulesList = _schedulesStream.value ?? [];

    // Update selected schedule.
    _schedulesList[index] = schedule;

    // Update stream.
    _schedulesStream.sink.add(_schedulesList);
  }

  Future<void> getSchedule({required int scheduleId}) async {
    // Get schedule by id.
    UsersResponse<Map> response =
        await _api.schedules.getSchedule(scheduleId: scheduleId);

    Schedule? schedule;
    if (response.response != null) {
      schedule = Schedule.fromMap(response.response as Map<String, dynamic>);
      late int index;

      // Get selected schedule.
      for (var item in _schedulesStream.value ?? []) {
        if (item!.id == scheduleId) {
          schedule = item;
          index = (_schedulesStream.value ?? []).indexOf(item);
          break;
        }
      }

      // Get schedules list.
      List<Schedule?> _schedulesList =
          _schedulesStream.value ?? [];

      // Change selected.
      _schedulesList[index] = schedule;
      _schedulesStream.sink.add(_schedulesList);
    }
  }

  Future<List<ScheduledPlaylist>> getScheduledPlaylists({
    required int? scheduleId,
  }) async {
    List<ScheduledPlaylist> _items = [];
    if (scheduleId == null) return _items;
    UsersResponse<List> response =
        await _api.schedules.getScheduledPlaylists(scheduleId: scheduleId);
    // If schedule was deleted.
    if (response.response?.isNotEmpty ?? false) {
      for (var item in response.response ?? []) {
        _items.add(ScheduledPlaylist.fromMap(item));
      }
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }

    Map<int, List<ScheduledPlaylist>> _caches =
        scheduledPlaylistsStream.value ?? {};
    _caches[scheduleId] = _items;
    scheduledPlaylistsStream.sink.add(_caches);

    return _items;
  }

  Future updateScheduledPlaylists({
    required List<ScheduledPlaylist> playlists,
    required int? scheduleId,
    Map<int, bool>? selectedDays,
    int? selectedPlaylistId,
  }) async {
    updateScheduledPlaylistsUi(playlists: playlists, scheduleId: scheduleId);

    List<Map> _playlists = [];

    for (ScheduledPlaylist _playlist in playlists) {
      Map _data = {
        'playlistId': _playlist.playlist?.id,
        'startSeconds': _playlist.startSeconds,
        'endSeconds': _playlist.endSeconds,
        'endDay': null,
        'startDay': null,
      };
      if (_playlist.playlist?.id?.toInt() == selectedPlaylistId) {
        _data['onMonday'] = selectedDays?[0];
        _data['onTuesday'] = selectedDays?[1];
        _data['onWednesday'] = selectedDays?[2];
        _data['onThursday'] = selectedDays?[3];
        _data['onFriday'] = selectedDays?[4];
        _data['onSaturday'] = selectedDays?[5];
        _data['onSunday'] = selectedDays?[6];
      }

      _playlists.add(_data);
    }

    UsersResponse<List> response =
        await _api.schedules.updateScheduledPlaylists(
      scheduleId: scheduleId,
      playlists: _playlists,
    );

    // If schedule was deleted.
    if (response.response != null && response.response!.isNotEmpty) {
      // await getSchedule(scheduleId: scheduleId);
      await getSchedulesByWorkspaceId();
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> deleteSchedule({required Schedule schedule}) async {
    // Delete schedule.
    UsersResponse<bool> response =
        await _api.schedules.deleteSchedule(scheduleId: schedule.id);

    // If schedule was deleted.
    if (response.response!) {
      // Changed stream.
      _schedulesStream.sink.add(
          (_schedulesStream.stream.value ?? [])
            ..remove(schedule));
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> assign({required Schedule schedule}) async {
    List<Map<String, int?>> devices = [];
    schedule.assignedDevices!.forEach((_device) {
      devices.add({'id': _device.id as int});
    });

    // Delete schedule.
    UsersResponse<bool> response =
        await _api.schedules.assign(scheduleId: schedule.id, devices: devices);

    // If schedule was deleted.
    if (response.response!) {
      List<Schedule?> _schedulesList =
          _schedulesStream.stream.value ?? [];
      for (var _schedule in _schedulesList) {
        if (_schedule!.id == schedule.id) {
          _schedulesList.remove(_schedule);
          _schedulesList.add(schedule);
          break;
        }
      }

      // Changed stream.
      _schedulesStream.sink.add(_schedulesList);
    } else if (response.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: response.error!.message);
    }
  }

  Future<void> updateSchedule({
    required Schedule schedule,
    required double? end,
    required double? start,
    required String scheduleName,
  }) async {
    // Update schedule.
    await _api.schedules.updateSchedule(
      scheduleId: schedule.id,
      end: end,
      start: start,
      scheduleName: scheduleName,
    );

    // Changed stream.
    // int index = _schedulesStream.stream.value.indexOf(schedule);
    List<Schedule?> _schedulesList =
        _schedulesStream.stream.value ?? [];
    Schedule? _schedule;
    late int index;

    // Get selected schedule.
    for (var item in _schedulesStream.value ?? []) {
      if (item!.id == schedule.id) {
        _schedule = item;
        index = (_schedulesStream.value ?? []).indexOf(item);
        break;
      }
    }

    _schedulesList[index] = Schedule(
      id: _schedule!.id,
      scheduleName: scheduleName,
      endDate: end,
      startDate: start,
      location: _schedule.location,
      assignedDevices: _schedule.assignedDevices,
      positionNumber: _schedule.positionNumber,
      scheduledPlaylists: _schedule.scheduledPlaylists,
      createdTimestamp: _schedule.createdTimestamp,
      modifiedTimestamp: _schedule.modifiedTimestamp,
    );

    _schedulesStream.sink.add(_schedulesList);
  }

  Future<void> reorderSchedules({
    List<Map<String, int?>>? reorderedData,
  }) async {
    UsersResponse<bool> operationIsSucceeded =
        await _api.schedules.reorderSchedules(reorderedData: reorderedData);

    if (operationIsSucceeded.error?.message != null) {
      // Show message.
      Dialogs().showMessage(title: operationIsSucceeded.error!.message);
    }
  }

  // ///
  // /// [cutCrossedPlaylists] function will get an selected schedule playlist
  // /// as an argument.
  // ///
  // /// Function gets all scheduled playlists and try to find crossed ranges in new playlist
  // /// and older scheduled playlists.
  // ///
  // /// If function found  such playlists, will divide the crossed playlist
  // /// otherwise will keep playlist.
  // ///
  // /// [cutCrossedPlaylists] returns changed playlists.
  // ///
  // List<ScheduledPlaylist> cutCrossedPlaylists({
  //   required ScheduledPlaylist selectedPlaylist,
  //   required ScheduleType scheduleType,
  //   required int? scheduleId,
  // }) {
  //   // Slices playlists initial value.
  //   List<ScheduledPlaylist> _slicesPlaylists = [];

  //   ScheduledPlaylist? selectedPlaylistCopy = selectedPlaylist?.copyWith();

  //   if (selectedPlaylistCopy.id == null) return _slicesPlaylists;

  //   // Set cheduled playlists initial value.
  //   List<ScheduledPlaylist>? _playlists = [];

  //   // get scheduled playlists by schedule id.
  //   for (var _schedule in _schedulesStream.value ?? []) {
  //     if (_schedule?.id == scheduleId) {
  //       _playlists = _schedule!.scheduledPlaylists;
  //       break;
  //     }
  //   }

  //   if (_playlists!.isEmpty) {
  //     return _slicesPlaylists..add(selectedPlaylist);
  //   }

  //   // Relative seconds convert to absolute seconds
  //   // and sort by scheduled playlist's start seconds.
  //   _playlists = _playlists.map((_playlist) {
  //     return _playlist?.copyWith(
  //       startSeconds: (DateHelper.dayWithSeconds * _playlist.startDay!) +
  //           _playlist.startSeconds!,
  //       endSeconds: (DateHelper.dayWithSeconds * _playlist.endDay!) +
  //           _playlist.endSeconds!,
  //     );
  //   }).toList()
  //     ..sort((a, b) => a.startSeconds!.compareTo(b.startSeconds!));

  //   if (scheduleType == ScheduleType.Update) {
  //     _playlists.removeWhere((_) => _.id == selectedPlaylistCopy?.id);
  //   }

  //   // Relative seconds convert to absolute seconds.
  //   selectedPlaylistCopy = selectedPlaylistCopy?.copyWith(
  //     startSeconds:
  //         (DateHelper.dayWithSeconds * selectedPlaylistCopy.startDay!) +
  //             selectedPlaylistCopy.startSeconds!,
  //     endSeconds: (DateHelper.dayWithSeconds * selectedPlaylistCopy.endDay!) +
  //         selectedPlaylistCopy.endSeconds!,
  //   );

  //   bool selectedPlaylistShouldNotBeIncluded = false;

  //   // Get matches playlists.
  //   for (var _playlist in _playlists) {
  //     // If this playlist fully included in selected playlist.
  //     if (_playlist.startSeconds! > selectedPlaylistCopy.startSeconds! &&
  //         _playlist.endSeconds! < selectedPlaylistCopy.endSeconds!) {
  //       continue;
  //     }
  //     // // If selected playlist fully included in this playlist.
  //     else if (_playlist.startSeconds! < selectedPlaylistCopy.startSeconds! &&
  //         _playlist.endSeconds! > selectedPlaylistCopy.endSeconds!) {
  //       // Convert playlist's absolute seconds to relative and
  //       ScheduledPlaylist _slicedPlaylistFirstPart = _playlist?.copyWith(
  //         endSeconds: selectedPlaylist.startSeconds,
  //         endDay: selectedPlaylist.startDay,
  //         startSeconds: _playlist.startSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.startDay!),
  //       );
  //       ScheduledPlaylist _slicedPlaylistSecondPart = _playlist?.copyWith(
  //         startSeconds: selectedPlaylist.endSeconds,
  //         startDay: selectedPlaylist.endDay,
  //         endSeconds: _playlist.endSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.endDay!),
  //       );

  //       if (selectedPlaylist.playlist?.id == _playlist.playlist?.id) {
  //         selectedPlaylistShouldNotBeIncluded = true;
  //         _playlist = _playlist?.copyWith(
  //           endSeconds: _playlist.endSeconds! -
  //               (DateHelper.dayWithSeconds * _playlist.endDay!),
  //           startSeconds: _playlist.startSeconds! -
  //               (DateHelper.dayWithSeconds * _playlist.startDay!),
  //         );
  //       }

  //       if (!selectedPlaylistShouldNotBeIncluded) {
  //         // Add in sliced playlists object.
  //         _slicesPlaylists
  //             .addAll([_slicedPlaylistFirstPart, _slicedPlaylistSecondPart]);
  //       } else {
  //         _slicesPlaylists.add(_playlist);
  //       }
  //       continue;
  //     }
  //     // If selected playlist before than this playlist.
  //     else if (_playlist.startSeconds! > selectedPlaylistCopy.startSeconds! &&
  //         _playlist.startSeconds! < selectedPlaylistCopy.endSeconds!) {
  //       // Convert playlist's absolute seconds to relative.
  //       ScheduledPlaylist _slicedPlaylist = _playlist?.copyWith(
  //         startSeconds: selectedPlaylist.endSeconds,
  //         startDay: selectedPlaylist.endDay,
  //         endSeconds: _playlist.endSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.endDay!),
  //       );

  //       if (selectedPlaylist.playlist?.id == _playlist.playlist?.id) {
  //         _slicedPlaylist = _slicedPlaylist?.copyWith(
  //           startSeconds: selectedPlaylist.startSeconds,
  //           startDay: selectedPlaylist.startDay,
  //         );
  //         selectedPlaylistShouldNotBeIncluded = true;
  //       }

  //       // Add in sliced playlists object.
  //       _slicesPlaylists.add(_slicedPlaylist);
  //       continue;
  //     }
  //     // If selected playlist after than this playlist.
  //     else if (_playlist.endSeconds! > selectedPlaylistCopy.startSeconds! &&
  //         _playlist.startSeconds! < selectedPlaylistCopy.endSeconds!) {
  //       // Convert playlist's absolute seconds to relative.
  //       ScheduledPlaylist _slicedPlaylist = _playlist?.copyWith(
  //         endSeconds: selectedPlaylist.startSeconds,
  //         endDay: selectedPlaylist.startDay,
  //         startSeconds: _playlist.startSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.startDay!),
  //       );

  //       if (selectedPlaylist.playlist?.id == _playlist.playlist?.id) {
  //         _slicedPlaylist = _slicedPlaylist?.copyWith(
  //           endSeconds: selectedPlaylist.endSeconds,
  //           endDay: selectedPlaylist.endDay,
  //         );
  //         selectedPlaylistShouldNotBeIncluded = true;
  //       }

  //       // Add in sliced playlists object.
  //       _slicesPlaylists.add(_slicedPlaylist);
  //       continue;
  //     } else {
  //       // Convert playlist's absolute seconds to relative.
  //       ScheduledPlaylist _slicedPlaylist = _playlist?.copyWith(
  //         endSeconds: _playlist.endSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.endDay!),
  //         startSeconds: _playlist.startSeconds! -
  //             (DateHelper.dayWithSeconds * _playlist.startDay!),
  //       );

  //       // Add in sliced playlists object.
  //       _slicesPlaylists.add(_slicedPlaylist);
  //     }
  //   }

  //   if (!selectedPlaylistShouldNotBeIncluded) {
  //     _slicesPlaylists.add(selectedPlaylist);
  //   }

  //   _slicesPlaylists =
  //       combineAdjacentSchedeledPlaylists(playlists: _slicesPlaylists);
  //   return _slicesPlaylists;
  // }

  // List<ScheduledPlaylist> combineAdjacentSchedeledPlaylists({
  //   required List<ScheduledPlaylist> playlists,
  // }) {
  //   // Relative seconds convert to absolute seconds
  //   // and sort by scheduled playlist's start seconds.
  //   List<ScheduledPlaylist> _playlists = playlists.map((_playlist) {
  //     return _playlist?.copyWith(
  //       startSeconds: (DateHelper.dayWithSeconds * _playlist.startDay!) +
  //           _playlist.startSeconds!,
  //       endSeconds: (DateHelper.dayWithSeconds * _playlist.endDay!) +
  //           _playlist.endSeconds!,
  //     );
  //   }).toList()
  //     ..sort((a, b) => a.startSeconds!.compareTo(b.startSeconds!));

  //   List<int> wiilRemove = [];
  //   for (var playlistIndex = 0;
  //       playlistIndex < _playlists.length;
  //       playlistIndex++) {
  //     if (playlistIndex > 0) {
  //       ScheduledPlaylist first = _playlists[playlistIndex - 1];
  //       ScheduledPlaylist last = _playlists[playlistIndex];

  //       if (last.playlist?.id == first.playlist?.id &&
  //           first.endSeconds! >= last.startSeconds!) {
  //         _playlists[playlistIndex - 1] =
  //             first?.copyWith(endDay: last.endDay, endSeconds: last.endSeconds);
  //         wiilRemove.add(playlistIndex);
  //       }
  //     }
  //   }

  //   wiilRemove.sort((a, b) => b.compareTo(a));
  //   wiilRemove.forEach((index) {
  //     _playlists.removeAt(index);
  //   });

  //   return _playlists.map((_) {
  //     return _?.copyWith(
  //         endSeconds: _.endSeconds! - (DateHelper.dayWithSeconds * _.endDay!),
  //         startSeconds:
  //             _.startSeconds! - (DateHelper.dayWithSeconds * _.startDay!));
  //   }).toList();
  // }

  static StreamTransformer scheduleStreamSort =
      StreamTransformer<List<Schedule>, List<Schedule>>.fromHandlers(
          handleData: (schedules, sink) {
    List<Schedule> sortedData = schedules
      ..sort(
        (schedule1, schedule2) {
          return schedule1.positionNumber!.compareTo(schedule2.positionNumber!);
        },
      );

    _schedules = sortedData;

    sink.add(sortedData);
  });
}

enum ScheduleType { Update, Add }
