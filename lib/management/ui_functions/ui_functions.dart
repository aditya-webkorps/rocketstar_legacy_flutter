import 'dart:core';
import 'dart:io';
import 'dart:math';

import 'package:boldcast_v3/model/notification/notification_display_type.dart';
import 'package:boldcast_v3/model/notification/notification_type.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/model/timeline_report.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/device.dart';
import 'package:boldcast_v3/model/device_group.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/playlist_template.dart';
import 'package:boldcast_v3/model/schedule.dart';
import 'package:boldcast_v3/model/schedule_event.dart';
import 'package:boldcast_v3/model/scheduled_playlist.dart';
import 'package:boldcast_v3/model/selected_droprdown.dart';
import 'package:boldcast_v3/ui/pages/schedules/calendar_view/calendar_view_styles.dart';

/// Contains actions specific for `UiFunctions`.
/// `UiFunctions` class is created and used in `AppModel` object.
/// Actions provided by this class should not be called directly from
///  UI layer and should be called only from Main Management class - app_model.dart.
class UiFunctions {
  final String homePage = 'Home';
  final String channelsPage = 'Channels';
  final String contentPage = 'Content';
  final String schedulesPage = 'Schedules';
  final String playersPage = 'Players';
  final String supportPage = 'Support';
  final String workspacePage = 'Workspace';
  final String recipientsPage = 'Recipients';
  final String streamsPage = 'Streams';
  final String streamsGroup = 'Streams';
  final String accountPage = 'Account';
  final String profilePage = 'Profile';
  final String accountSetupPage = 'AccountSetup';
  final String integrationsPage = "Integrations";
  final String digitalSignage = "Digital Signage";
  List<String?> routes = [];
  final List<String> _openedGroups = [];

  changeGroupOpeningState(bool value, String group) {
    if (value && !_openedGroups.contains(group)) {
      _openedGroups.add(group);
    } else if (!value && _openedGroups.contains(group)) {
      _openedGroups.remove(group);
    }
  }

  bool getGroupOpeningState(String group) => _openedGroups.contains(group);
  bool _deviceIsIpad = false;
  bool get deviceIsIpad => _deviceIsIpad;

  Future<bool> checkDeviceIsIpadOrNot() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    _deviceIsIpad = false;
    if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      if (iosInfo.localizedModel.toLowerCase().contains('ipad') ||
          'ipad'.contains(iosInfo.localizedModel.toLowerCase())) {
        _deviceIsIpad = true;
      }
    }

    return _deviceIsIpad;
  }

  void changePage({
    String? newPage,
    remove = false,
    String? currentPage,
    bool removeAll = false,
  }) {
    if (removeAll) {
      routes = [AppRoutes.home];
    } else if (remove) {
      if (routes.isNotEmpty && currentPage == routes.last) {
        routes.removeLast();
      }
    } else {
      if (routes.isEmpty) {
        routes.add(AppRoutes.home);
      } else {
        routes.add(newPage);
      }
    }
  }

  get page => routes.last ?? '';

  ///
  /// [detectEventsOverlapping] will check overlapped intervals.
  /// Function gets an [evants] as parameter and will return
  /// list of separated events as List<ScheduleEvent>
  ///
  List<ScheduleEvent> detectEventsOverlapping({
    required List<ScheduleEvent> events,
  }) {
    events.sort((event1Item, event2Item) =>
        event1Item.startDate!.compareTo(event2Item.startDate!));

    for (int j = 0; j < events.length; j++) {
      ScheduleEvent scheduleEvent = events[j];
      num? scheduleEventEndDate = scheduleEvent.endDate;
      num? playlistId = scheduleEvent.playlistId;
      String? playlistName = scheduleEvent.playlistName;
      if (j + 1 < events.length) {
        ScheduleEvent event = events[j + 1];
        // the case when the first schedule event is longer than second one
        if (scheduleEvent.endDate! > event.endDate!) {
          // just remove compare event
          // when playlists are the same
          // or scheduledEvent is already overlapped
          if (scheduleEvent.overlapped! ||
              scheduleEvent.playlistId == event.playlistId) {
            if (scheduleEvent.overlapped!) {
              // add the event into overlapped events lsit
              scheduleEvent.overlappedEvents!.add(event);
            }
            // remove the compared event from events list
            events.removeAt(j + 1);
            j = j - 1;
          } else {
            // store the overlappedevent index
            int indexOfOverlapedEvent = j + 1;
            // the case when the first event starts earlier than second
            if (scheduleEvent.startDate! < event.startDate!) {
              // generate the new event
              events[j] = ScheduleEvent.fromMap({
                'startDate': scheduleEvent.startDate,
                'endDate': event.startDate,
                'playlistId': scheduleEvent.playlistId,
                'playlistName': scheduleEvent.playlistName,
                'color': events[j].color,
                'schedule': scheduleEvent.schedule
              });
            } else {
              // otherwise remove the scheduleEvent from events list
              events.removeAt(j);
              j = j - 1;
              indexOfOverlapedEvent = j + 1;
            }
            // generate the overlapped event
            ScheduleEvent overlappingEvent = ScheduleEvent.fromMap({
              'startDate': event.startDate,
              'endDate': event.endDate,
              'playlistId': 0,
              'playlistName': '',
              'color': '#ff0000',
              'overlapped': true,
              'overlappedEvents': [scheduleEvent, event]
            });
            ScheduleEvent? event2;
            // if the scheduleEvent is longer than the event
            // store that as a separate event
            // for compare in next iterations
            if (scheduleEventEndDate! > event.endDate!) {
              event2 = ScheduleEvent.fromMap({
                'startDate': event.endDate,
                'endDate': scheduleEventEndDate,
                'playlistId': playlistId,
                'playlistName': playlistName,
                'color': scheduleEvent.color,
                'schedule': scheduleEvent.schedule
              });
            }
            // remove comparing event (event) from events list
            events.removeAt(j + 1);
            if (event2 != null) {
              // find and put the event intop the corresponding place
              bool isAdded = false;
              for (int start = j + 1; start < events.length; start++) {
                if (event2.startDate! < events[start].startDate!) {
                  events.insert(start, event2);
                  isAdded = true;
                  break;
                }
              }
              if (!isAdded) {
                events.add(event2);
              }
            }
            events.insert(indexOfOverlapedEvent, overlappingEvent);
          }
          continue;
        }
        if (scheduleEvent.endDate! <= event.endDate! &&
            scheduleEvent.endDate! > event.startDate!) {
          // just remove compared event
          // when playlists are the same
          // or scheduledEvent is already overlapped
          if (scheduleEvent.overlapped! ||
              scheduleEvent.playlistId == event.playlistId) {
            if (scheduleEvent.overlapped!) {
              // set the event into overlapped events list
              scheduleEvent.overlappedEvents!.add(event);
            }
            events[j + 1].startDate = scheduleEvent.endDate;
            events.sort((event1, event2) =>
                event1.startDate!.compareTo(event2.startDate!));
            // remove the event if both of the same playlist
            if (scheduleEvent.playlistId == event.playlistId) {
              events[j].endDate = event.endDate;
              // events.removeAt(j + 1);
            }
            j = j - 1;
          } else {
            int indexOfOverlapedEvent = j + 1;
            // the case when the first event starts earlier than second
            if (scheduleEvent.startDate! < event.startDate!) {
              events[j] = ScheduleEvent.fromMap({
                'startDate': scheduleEvent.startDate,
                'endDate': event.startDate,
                'playlistId': scheduleEvent.playlistId,
                'playlistName': scheduleEvent.playlistName,
                'color': scheduleEvent.color,
                'schedule': scheduleEvent.schedule
              });
            } else {
              // otherwise remove the scheduleEvent from events list
              events.removeAt(j);
              j = j - 1;
              indexOfOverlapedEvent = j + 1;
            }
            // generate overlapped event
            ScheduleEvent overlappingEvent = ScheduleEvent.fromMap({
              'startDate': event.startDate,
              'endDate': scheduleEventEndDate,
              'playlistId': 0,
              'playlistName': '',
              'color': '#ff0000',
              'overlapped': true,
              'overlappedEvents': [scheduleEvent, event]
            });
            ScheduleEvent? event2;
            // if the scheduleEvent is longer than the event
            // store that as a separate event
            // for compare in next iterations
            if (scheduleEventEndDate! < event.endDate!) {
              event2 = ScheduleEvent.fromMap({
                'startDate': scheduleEventEndDate,
                'endDate': event.endDate,
                'playlistId': playlistId,
                'playlistName': event.playlistName,
                'color': event.color,
                'schedule': event.schedule
              });
            }
            events.removeAt(j + 1);
            if (event2 != null) {
              // find and put the event intop the corresponding place
              bool isAdded = false;
              for (int start = j + 1; start < events.length; start++) {
                if (event2.startDate! < events[start].startDate!) {
                  events.insert(start, event2);
                  isAdded = true;
                  break;
                }
              }
              if (!isAdded) {
                events.add(event2);
              }
            }
            events.insert(indexOfOverlapedEvent, overlappingEvent);
          }
          continue;
        }
      }
    }
    // filter and remove the unneccessary events
    events =
        events.where((event1) => event1.startDate != event1.endDate).toList();
    for (int i = 0; i < events.length; i++) {
      // merge the overlapped events
      if (i + 1 < events.length) {
        // the case when the current and next events are overlapped events and
        // the events are merged
        if (events[i].overlapped! &&
            events[i + 1].overlapped! &&
            events[i].endDate! >= events[i + 1].startDate!) {
          events[i].endDate = events[i + 1].endDate;
          events[i + 1].overlappedEvents!.forEach((event1) {
            bool canAddoverlappedEvent = true;

            for (ScheduleEvent item in events[i].overlappedEvents!) {
              if (event1.playlistId == item.playlistId) {
                canAddoverlappedEvent = false;
                break;
              }
            }
            if (canAddoverlappedEvent) {
              events[i].overlappedEvents!.add(event1);
            }
          });
          events.removeAt(i + 1);
          i = i - 1;
        }
      }
    }
    return events;
  }

  // ///
  // /// Preparing data for generate TimelineItems
  // ///
  // Map<String, dynamic> prepareTimelineItems({
  //   required Device currentDevice,
  //   required int startDate,
  //   required int endDate,
  //   required Map<int?, Playlist?> playlistsByIds,
  //   required Map<int?, Schedule?> scheduleByIds,
  // }) {
  //   Map<String, dynamic> assignedDevice = {};
  //   List<ScheduleEvent> scheduleEvents = [];
  //   currentDevice.assignedSchedules?.forEach((scheduleInfo) {
  //     Schedule? schedule = scheduleByIds[scheduleInfo.id as int];
  //     if (schedule != null) {
  //       schedule.scheduledPlaylists?.forEach((scheduledPlaylist) {
  //         List<ScheduleEvent> events = generateEvents(
  //           scheduledPlaylist: scheduledPlaylist,
  //           startDateInTime: startDate,
  //           endDateInTime: endDate,
  //           schedule: schedule,
  //           playlistsByIds: playlistsByIds,
  //         );
  //         if (events != null) scheduleEvents.addAll(events);
  //       });
  //     }
  //   });
  //   scheduleEvents = detectEventsOverlapping(events: scheduleEvents);
  //   if (currentDevice.playlist?.id != null) {
  //     Playlist? playlist = playlistsByIds[currentDevice.playlist!.id as int];
  //     if (playlist != null) {
  //       scheduleEvents = setDefaultPlaylistIntoEventsList(
  //         defalultPlaylist: playlist,
  //         events: scheduleEvents,
  //         startDate: startDate,
  //         endDate: endDate,
  //       );
  //     }
  //   }

  //   assignedDevice['device'] = currentDevice;
  //   assignedDevice['events'] = scheduleEvents;
  //   return assignedDevice;
  // }

  // ///
  // /// [generateEvents] will generate list of events for every device.
  // /// Function gets an arguments:
  // /// [startDateInTime] and [endDateInTime] start and end milliseconds for selected week,
  // /// [playlistsByIds] playlist object,
  // /// [schedule] schedule object,
  // /// [scheduledPlaylist] scheduled playlist object,
  // /// Function will return scheduled events list as type of List<ScheduleEvent>։
  // ///
  // List<ScheduleEvent> generateEvents({
  //   required ScheduledPlaylist scheduledPlaylist,
  //   int? startDateInTime,
  //   int? endDateInTime,
  //   required Schedule schedule,
  //   required Map<int?, Playlist?> playlistsByIds,
  // }) {
  //   num? scheduleStartDate = schedule.startDate;
  //   num? scheduleEndDate = schedule.endDate;
  //   if (scheduleEndDate != null) {
  //     scheduleEndDate = scheduleEndDate + ((24 * 60 * 60 * 1000) - 1000);
  //   }
  //   num? startDate = schedule.startDate ?? 0;
  //   num? endDate = schedule.endDate ?? 0;
  //   const weekInMilliseconds = 7 * 24 * 60 * 60 * 1000; // week in miliseconds
  //   Playlist? playlist = playlistsByIds[scheduledPlaylist.playlist?.id as int];
  //   List<ScheduleEvent> events = [];
  //   if (playlist != null) {
  //     bool canContinue = false;
  //     if (startDate != null && endDate != null) {
  //       startDate = startDateInTime;
  //       endDate = endDateInTime;
  //       canContinue = true;
  //     } else if (startDate <= startDateInTime! && endDate > startDateInTime) {
  //       startDate = startDateInTime;
  //       if (endDate > endDateInTime!) {
  //         endDate = endDateInTime;
  //       }
  //       canContinue = true;
  //     } else if (startDate <= endDateInTime! && endDate > endDateInTime) {
  //       startDate = startDateInTime;
  //       endDate = endDateInTime;
  //       canContinue = true;
  //     } else if (startDate >= startDateInTime && endDate <= endDateInTime) {
  //       canContinue = true;
  //     }
  //     if (canContinue) {
  //       for (int i = startDate as int;
  //           i <= endDate!;
  //           i = i + weekInMilliseconds) {
  //         bool canCreateEvent = true;
  //         num generatedStartDate = getDateForCurrentWeek(
  //                 scheduledPlaylist.startDay!,
  //                 scheduledPlaylist.startSeconds!,
  //                 i)
  //             .millisecondsSinceEpoch;
  //         num generatedEndDate = getDateForCurrentWeek(
  //                 scheduledPlaylist.endDay!, scheduledPlaylist.endSeconds!, i)
  //             .millisecondsSinceEpoch;
  //         if (scheduleStartDate != null &&
  //             generatedStartDate < scheduleStartDate) {
  //           generatedStartDate = scheduleStartDate;
  //         }
  //         if (scheduleEndDate != null && generatedEndDate > scheduleEndDate) {
  //           generatedEndDate = scheduleEndDate;
  //         }
  //         if (generatedEndDate <= generatedStartDate) {
  //           canCreateEvent = false;
  //         }
  //         if (canCreateEvent) {
  //           ScheduleEvent event = ScheduleEvent.fromMap({
  //             'startDate': generatedStartDate.toInt(),
  //             'endDate': generatedEndDate.toInt(),
  //             'playlistName': playlist.playlistName,
  //             'id': scheduledPlaylist.id,
  //             'color': playlist.color,
  //             'playlistId': scheduledPlaylist.playlist!.id,
  //             'schedule': {'id': schedule.id, 'name': schedule.scheduleName}
  //           });
  //           events.add(event);
  //         }
  //       }
  //     }
  //   }
  //   return events;
  // }

  DateTime getDateForCurrentWeek(
    num weekday,
    num seconds,
    num dateInMiliseconds,
  ) {
    DateTime date =
        DateTime.fromMillisecondsSinceEpoch(dateInMiliseconds as int);
    num hours = (seconds / 3600).floor();
    num minutes = ((seconds - (hours * 3600)) / 60).floor();
    num weekdayofDate = getWeekDay(date)!;
    num day = date.day - weekdayofDate;
    if (weekday < weekdayofDate) {
      weekday = weekday + 7;
    }
    return new DateTime(date.year, date.month, day + weekday as int,
        hours as int, minutes as int, 0);
  }

  num? getWeekDay(dynamic date) {
    if (!(date.runtimeType == DateTime)) {
      date = DateTime(date);
    }
    return date.weekday - 1 < 0 ? 6 : date.weekday - 1;
  }

  ///
  /// [setDefaultPlaylistIntoEventsList] will insert default playlist into scheuledplaylists.
  /// Function gets an arguments:
  /// [startDate] and [endDate] start and end milliseconds for selected week,
  /// [defalultPlaylist] playlist object,
  /// [events] scheduled playlists,
  /// Function will return scheduled events list as type of List<ScheduleEvent>։
  ///
  List<ScheduleEvent> setDefaultPlaylistIntoEventsList({
    Playlist? defalultPlaylist,
    required List<ScheduleEvent> events,
    num? startDate,
    required num endDate,
  }) {
    endDate = endDate + (24 * 60 * 60 * 1000);
    if (events.length > 0) {
      int startOfLoop = 0;
      if (events[0].startDate! > startDate!) {
        ScheduleEvent event = ScheduleEvent.fromMap({
          'startDate': startDate,
          'endDate': events[0].startDate,
          'playlistName': defalultPlaylist!.playlistName,
          'id': 0,
          'color': defalultPlaylist.color,
          'playlistId': defalultPlaylist.id,
          'schedule': {'id': null, 'name': 'Default Channel'}
        });
        events.insert(0, event);
        startOfLoop = startOfLoop + 1;
      }
      for (int i = startOfLoop; i < events.length; i++) {
        if (i + 1 >= events.length) {
        } else {
          if (events[i].endDate! < events[i + 1].startDate!) {
            ScheduleEvent event = ScheduleEvent.fromMap({
              'startDate': events[i].endDate,
              'endDate': events[i + 1].startDate,
              'playlistName': defalultPlaylist!.playlistName,
              'id': 0,
              'color': defalultPlaylist.color,
              'playlistId': defalultPlaylist.id,
              'schedule': {'id': null, 'name': 'Default Channel'}
            });
            events.insert(i, event);
            i = i + 1;
            continue;
          }
        }
      }
      if (events[events.length - 1].endDate! < endDate) {
        ScheduleEvent event = ScheduleEvent.fromMap({
          'startDate': events[events.length - 1].endDate,
          'endDate': endDate,
          'playlistName': defalultPlaylist!.playlistName,
          'id': 0,
          'color': defalultPlaylist.color,
          'playlistId': defalultPlaylist.id,
          'schedule': {'id': null, 'name': 'Default Channel'}
        });
        events.add(event);
      }
    } else {
      ScheduleEvent event = ScheduleEvent.fromMap({
        'startDate': startDate,
        'endDate': endDate,
        'playlistName': defalultPlaylist!.playlistName,
        'id': 0,
        'color': defalultPlaylist.color,
        'playlistId': defalultPlaylist.id,
        'schedule': {'id': null, 'name': 'Default Channel'}
      });
      events.add(event);
    }
    return events;
  }

  List<DropdownMenuItem<SelectedDropdown>> generateDropdownItems({
    required List<PlaylistTemplate?> templates,
    required List<Playlist?> favorites,
  }) {
    List<DropdownMenuItem<SelectedDropdown>> dropDownMenu = [];
    BuildContext context = AppKeys.navigatorKey.currentState!.overlay!.context;
    List<DropdownMenuItem<SelectedDropdown>> _templatesDropdownItem =
        List.generate(templates.length, (int index) {
      SelectedDropdown _dropdownItem;
      _dropdownItem = SelectedDropdown(
        type: TEMPLATE,
        id: templates[index]!.id,
        name: templates[index]!.playlistName,
      );

      return DropdownMenuItem<SelectedDropdown>(
        key: UniqueKey(),
        child: Text('  ${_dropdownItem.name}'),
        value: _dropdownItem,
      );
    });

    List<DropdownMenuItem<SelectedDropdown>> _favoritesDropdownItem =
        List.generate(
      favorites.length,
      (int index) {
        SelectedDropdown _dropdownItem;

        _dropdownItem = SelectedDropdown(
          type: PLAYLIST,
          id: favorites[index]!.id,
          name: favorites[index]!.playlistName,
        );

        return DropdownMenuItem<SelectedDropdown>(
          key: UniqueKey(),
          child: Text('  ${_dropdownItem.name}'),
          value: _dropdownItem,
        );
      },
    );

    DropdownMenuItem<SelectedDropdown> templateHeader =
        DropdownMenuItem<SelectedDropdown>(
      key: UniqueKey(),
      child: Text(
        AppLocalizations.of(context)!.templates,
        style: Theme.of(context)
            .primaryTextTheme
            .labelLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      value: null,
    );
    DropdownMenuItem<SelectedDropdown> favoriteHeader =
        DropdownMenuItem<SelectedDropdown>(
      key: UniqueKey(),
      child: Text(
        AppLocalizations.of(context)!.favorites,
        style: Theme.of(context)
            .primaryTextTheme
            .labelLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      value: null,
    );

    if (_favoritesDropdownItem != null && _favoritesDropdownItem.isNotEmpty) {
      dropDownMenu = dropDownMenu
        ..add(favoriteHeader)
        ..addAll(_favoritesDropdownItem);
    }

    if (_templatesDropdownItem.isNotEmpty) {
      dropDownMenu = dropDownMenu
        ..add(templateHeader)
        ..addAll(_templatesDropdownItem);
    }

    return dropDownMenu;
  }

  List<DropdownMenuItem<int>> generateHoursDropdown() {
    return List.generate(24, (int hour) {
      String text = '$hour';
      if (text.length == 1) {
        text = '0$text';
      }
      return DropdownMenuItem<int>(
        value: hour,
        child: Text(text),
      );
    });
  }

  List<DropdownMenuItem<int>> generateWeekdaysDropdown() {
    return List.generate(DateTime.daysPerWeek, (int weekday) {
      String text = DateHelper.weekdays[weekday];

      return DropdownMenuItem<int>(
        value: weekday,
        child: Text(text),
      );
    });
  }

  List<DropdownMenuItem<int>> generateMinutesDropdown() {
    return List.generate(60, (int minute) {
      String text = '$minute';
      if (text.length == 1) {
        text = '0$text';
      }
      return DropdownMenuItem<int>(
        value: minute,
        child: Text(text),
      );
    });
  }

  List<Widget> getDeviceEventsView({
    required num? hourSectionHeight,
    required num hourSectionWidth,
    required TimelineReport? report,
    required Function(ScheduledPlaylist) onTap,
  }) {
    List<Widget> _items = [];

    return _items;
  }

  // List<Positioned> getScheduledPlaylistWidgets({
  //   required num? hourSectionHeight,
  //   required num hourSectionWidth,
  //   required List<ScheduledPlaylist>? scheduledPlaylists,
  //   required Function(ScheduledPlaylist) onTap,
  // }) {
  //   final CalendarViewStyles _styles = CalendarViewStyles();
  //   List<Positioned> children = [];
  //   Map<int, List<ScheduledPlaylist>> _scheduledPlaylistsInDays = {};
  //   List<int?> _shownPlaylists = [];
  //   if (scheduledPlaylists == null || scheduledPlaylists.isEmpty)
  //     return children;

  //   // Sort scheduled playlists by start day..
  //   scheduledPlaylists = scheduledPlaylists.toList()
  //     ..sort((a, b) => a.startDay!.compareTo(b.startDay!));

  //   // Divide scheduled playlists into days.
  //   for (ScheduledPlaylist scheduledPlaylist in scheduledPlaylists) {
  //     ScheduledPlaylist _scheduledPlaylist = scheduledPlaylist;
  //     for (int _weekday = _scheduledPlaylist.startDay!;
  //         _weekday <= _scheduledPlaylist.endDay!;
  //         _weekday++) {
  //       _scheduledPlaylistsInDays[_weekday] ??= [];
  //       List playlistPerDay = _scheduledPlaylistsInDays[_weekday]!;
  //       if (!playlistPerDay.contains(_scheduledPlaylist)) {
  //         if (_weekday == _scheduledPlaylist.startDay &&
  //             _weekday < _scheduledPlaylist.endDay!) {
  //           _scheduledPlaylist = _scheduledPlaylist?.copyWith(
  //               endSeconds: DateHelper.dayWithSeconds,
  //               startSeconds: scheduledPlaylist.startSeconds);
  //         } else if (_weekday == _scheduledPlaylist.endDay &&
  //             _weekday > _scheduledPlaylist.startDay!) {
  //           _scheduledPlaylist = _scheduledPlaylist?.copyWith(
  //               startSeconds: 0, endSeconds: scheduledPlaylist.endSeconds);
  //         }
  //         if (_weekday > _scheduledPlaylist.startDay! &&
  //             _weekday < _scheduledPlaylist.endDay!) {
  //           _scheduledPlaylist = _scheduledPlaylist?.copyWith(
  //             endSeconds: DateHelper.dayWithSeconds,
  //             startSeconds: 0,
  //           );
  //         }

  //         _scheduledPlaylistsInDays[_weekday]!.add(_scheduledPlaylist);

  //         _scheduledPlaylistsInDays[_weekday]!.sort((a, b) {
  //           return a.startSeconds!.compareTo(b.startSeconds!);
  //         });
  //       }
  //     }
  //   }

  //   _scheduledPlaylistsInDays.forEach(
  //     (_weekday, _playlists) {
  //       for (ScheduledPlaylist _scheduledPlaylist in _playlists) {
  //         Playlist? _playlist;

  //         for (Playlist? eachPlaylist
  //             in (AppModel().playlist.playlistsStream.value ??
  //                 [])) {
  //           if (eachPlaylist?.id != null &&
  //               eachPlaylist?.id == _scheduledPlaylist.playlist?.id) {
  //             _playlist = eachPlaylist;
  //             break;
  //           }
  //         }

  //         if (_playlist == null) return;

  //         String hexString = _playlist.color!.replaceFirst('#', '0xff');

  //         // Playlist default color.
  //         Color _playlistColor = Colors.grey;

  //         // Try to get playlist color.
  //         try {
  //           _playlistColor = Color(int.parse(hexString));
  //         } catch (e) {}

  //         // Scheduled playlist top position.
  //         double topPositon = _weekday * (hourSectionHeight as double);

  //         // Scheduled playlist left position.
  //         double leftPositon = (_scheduledPlaylist.startSeconds! /
  //                 DateHelper.hourWithSeconds /
  //                 2) *
  //             (hourSectionWidth);

  //         // Scheduled playlist width.
  //         double _width = ((_scheduledPlaylist.endSeconds! -
  //                     _scheduledPlaylist.startSeconds!) /
  //                 DateHelper.hourWithSeconds /
  //                 2) *
  //             hourSectionWidth;

  //         _width = _width - _styles.scheduledPlaylistSpace;
  //         if (_width.isNegative) _width = 0;

  //         // Theme object.
  //         ThemeData theme =
  //             Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

  //         // Playlist's initial name.
  //         String? _playlistName = '';

  //         // If scheduled playlist is now shown, set playlist name.
  //         if (!_shownPlaylists.contains(_scheduledPlaylist.id)) {
  //           _shownPlaylists.add(_scheduledPlaylist.id);
  //           _playlistName = _playlist.playlistName;
  //         }

  //         // Positioned widget.
  //         Positioned child = Positioned(
  //           top: topPositon + _styles.chartHoursSectionHeight,
  //           left: leftPositon + _styles.scheduledPlaylistSpace,
  //           child: GestureDetector(
  //             onTap: () {
  //               onTap(_scheduledPlaylist);
  //             },
  //             child: Container(
  //               height: hourSectionHeight - _styles.scheduledPlaylistSpace,
  //               width: _width,
  //               padding: _styles.scheduledPlaylistNamePadding,
  //               decoration: BoxDecoration(
  //                 color: _playlistColor,
  //                 borderRadius: _styles.scheduledPlaylistBorderRadius,
  //               ),
  //               child: Text(
  //                 _playlistName!,
  //                 style: theme.primaryTextTheme.display3!?.copyWith(
  //                     fontWeight: AppThemes.FONTWEIGHT_BOLD,
  //                     color: theme.scaffoldBackgroundColor),
  //               ),
  //             ),
  //           ),
  //         );
  //         children.add(child);
  //       }
  //     },
  //   );

  //   return children;
  // }

  // List<Positioned> getOverlappingSchedulesInDevicePage({
  //   required double hourSectionHeight,
  //   required double hourSectionWidth,
  //   required Map<int, List<ScheduledPlaylist>> scheduledPlaylistsInDays,
  // }) {
  //   List<Positioned> overlappingWidgets = [];
  //   Map<int, bool> willRenderNextDay = {};
  //   List<Map<String, dynamic>> overlappingSeconds = [];
  //   for (int day in scheduledPlaylistsInDays.keys) {
  //     List<ScheduledPlaylist> _scheduledPlaylists =
  //         scheduledPlaylistsInDays[day]!;
  //     List<int> _scheduledPlaylistsEndSeconds = [];

  //     if (_scheduledPlaylists.length == 1) continue;

  //     for (int _scheduledPlaylistIndex = 0;
  //         _scheduledPlaylistIndex < _scheduledPlaylists.length - 1;
  //         _scheduledPlaylistIndex++) {
  //       ScheduledPlaylist _scheduledPlaylist =
  //           _scheduledPlaylists[_scheduledPlaylistIndex];

  //       if (!_scheduledPlaylistsEndSeconds
  //           .contains(_scheduledPlaylist.endSeconds)) {
  //         if (_scheduledPlaylist.endSeconds != null) {
  //           _scheduledPlaylistsEndSeconds.add(_scheduledPlaylist.endSeconds!);
  //         }
  //       }

  //       int index = _scheduledPlaylistIndex;
  //       index = getLastOverlappingInDevicesPage(
  //         scheduledPlaylists: _scheduledPlaylists,
  //         start: index,
  //       );

  //       if (_scheduledPlaylist.endDay! > day) {
  //         willRenderNextDay[day] ??= true;
  //       } else {
  //         willRenderNextDay[day] ??= false;
  //       }
  //       index == _scheduledPlaylistIndex ? index = index + 1 : null;
  //       ScheduledPlaylist nextPlaylist = _scheduledPlaylists[index];

  //       if (_scheduledPlaylist.playlist!.id ==
  //               _scheduledPlaylists[index].playlist!.id &&
  //           _scheduledPlaylist.schedule!.id ==
  //               _scheduledPlaylists[index].schedule!.id) {
  //         _scheduledPlaylistIndex = index - 1;
  //         continue;
  //       }

  //       if (_scheduledPlaylistIndex == index) break;

  //       int? _endSeconds = 0;
  //       int? _startSeconds =
  //           _scheduledPlaylists[_scheduledPlaylistIndex + 1].startSeconds;

  //       if (willRenderNextDay[day - 1] ?? false) {
  //         _startSeconds = 0;
  //       }

  //       if (_scheduledPlaylist.endSeconds! < nextPlaylist.endSeconds!) {
  //         _endSeconds = _scheduledPlaylist.endSeconds;
  //       } else {
  //         _endSeconds = nextPlaylist.endSeconds;
  //       }

  //       bool ignoreNewOverlap = false;
  //       for (var _overlappedIndex = 0;
  //           _overlappedIndex < overlappingSeconds.length;
  //           _overlappedIndex++) {
  //         if (day == overlappingSeconds[_overlappedIndex]['weekday'] &&
  //             overlappingSeconds[_overlappedIndex]['end'] == _startSeconds) {
  //           overlappingSeconds[_overlappedIndex]['end'] = _endSeconds;
  //           ignoreNewOverlap = true;
  //         }
  //       }

  //       if (_scheduledPlaylist.endSeconds! <
  //           _scheduledPlaylistsEndSeconds.reduce(max)) {
  //         // _startSeconds = nextPlaylist.startSeconds;
  //         // _endSeconds = _scheduledPlaylistsEndSeconds.reduce(max);
  //         _endSeconds = _scheduledPlaylistsEndSeconds.reduce(max);
  //       }

  //       if (!ignoreNewOverlap) {
  //         overlappingSeconds.add({
  //           'start': _startSeconds,
  //           'end': _endSeconds,
  //           'weekday': day,
  //           'startOnNextDay': willRenderNextDay[day - 1] ?? false
  //         });
  //       }
  //       if (_scheduledPlaylists.length > index) {
  //         _scheduledPlaylistIndex = index - 1;
  //       }
  //     }
  //   }

  //   for (Map<String, dynamic> _overlappingSeconds in overlappingSeconds) {
  //     double hoursWidth = hourSectionWidth * 12;
  //     double? _left =
  //         _overlappingSeconds['start'] / DateHelper.dayWithSeconds * hoursWidth;
  //     double? _top = _overlappingSeconds['weekday'] * hourSectionHeight + 15;
  //     double _width =
  //         (_overlappingSeconds['end'] - _overlappingSeconds['start']) /
  //             DateHelper.dayWithSeconds *
  //             hoursWidth;

  //     _width -= CalendarViewStyles().scheduledPlaylistSpace;

  //     if (_overlappingSeconds['startOnNextDay'] as bool) _left = 0.0;

  //     if (_width.isNegative || _left!.isNegative) continue;

  //     Positioned overlappingWidget = Positioned(
  //       top: _top,
  //       left: _left,
  //       child: Container(
  //         alignment: Alignment.center,
  //         width: _width,
  //         color: Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context)
  //             .primaryColorDark,
  //         height: hourSectionHeight - 3,
  //         child: Stack(
  //           children: <Widget>[
  //             Align(
  //               alignment: Alignment.center,
  //               child: Icon(
  //                 Icons.report_problem,
  //                 color: Theme.of(
  //                         AppKeys.navigatorKey.currentState!.overlay!.context)
  //                     .scaffoldBackgroundColor,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //     overlappingWidgets.add(overlappingWidget);
  //   }
  //   return overlappingWidgets;
  // }

  int getLastOverlappingInDevicesPage({
    required List<ScheduledPlaylist> scheduledPlaylists,
    required int start,
  }) {
    int startDay = start;

    ScheduledPlaylist _first = scheduledPlaylists[start];
    for (var i = startDay; i < scheduledPlaylists.length - 1; ++i) {
      bool overlapAsSuffix =
          _first.endSeconds! > scheduledPlaylists[i + 1].startSeconds!;
      bool needsBreakIterator = false;
      if (scheduledPlaylists.length > i + 2) {
        needsBreakIterator = scheduledPlaylists[i + 1].endSeconds! <
            scheduledPlaylists[i + 2].startSeconds!;
      }

      if (overlapAsSuffix) {
        startDay = i;
        if (scheduledPlaylists[i + 1].startSeconds! <
            scheduledPlaylists[start].endSeconds!) {
          ++startDay;
        }
        if (needsBreakIterator) break;
        continue;
      } else {
        break;
      }
    }
    return startDay;
  }

  List<DropdownMenuItem<int>> generatePlaylistDropdownItems({
    required List<Playlist?> playlist,
  }) {
    List<DropdownMenuItem<int>> dropDownMenu = [];
    if (playlist != null) {
      dropDownMenu = [];

      for (var _playlist in playlist) {
        if (_playlist?.id != null) {
          dropDownMenu.add(DropdownMenuItem<int>(
            child: Text(_playlist!.playlistName!),
            value: _playlist.id,
          ));
        }
      }
    }
    return dropDownMenu;
  }

  List<DropdownMenuItem<int>> generateRecipientGroupsDropdownItems({
    List<RecipientGroup?>? groups,
  }) {
    List<DropdownMenuItem<int>> dropDownMenu = [];

    groups ??= AppModel().recipientsGroups.recipientGroups.values.toList();
    if (groups != null) {
      dropDownMenu = [];

      for (RecipientGroup? _group in groups) {
        if (_group?.id != null) {
          dropDownMenu.add(DropdownMenuItem<int>(
            child: Text(_group!.groupName!),
            value: _group.id,
          ));
        }
      }
    }
    return dropDownMenu;
  }

  List<DropdownMenuItem<int>> generateDisplayTypesDropdownItems({
    List<NotificationDisplayType?>? types,
  }) {
    List<DropdownMenuItem<int>> dropDownMenu = [];

    types ??= AppModel().notifications.displayTypes.values.toList();

    dropDownMenu = [];

    for (NotificationDisplayType? _type in types) {
      if (_type?.id != null) {
        dropDownMenu.add(DropdownMenuItem<int>(
          child: Text(_type?.typeName ?? ''),
          value: _type?.id,
        ));
      }
    }
    return dropDownMenu;
  }

  List<DropdownMenuItem<int>> generateTypesDropdownItems({
    List<NotificationType?>? types,
  }) {
    List<DropdownMenuItem<int>> dropDownMenu = [];

    types ??= AppModel().notifications.notificationTypes.values.toList();
    if (types != null) {
      dropDownMenu = [];

      for (NotificationType? _type in types) {
        if (_type?.id != null) {
          dropDownMenu.add(DropdownMenuItem<int>(
            child: Text(_type?.name ?? ''),
            value: _type?.id,
          ));
        }
      }
    }
    return dropDownMenu;
  }

  List<DropdownMenuItem<int>> generatedeviceGroupDropdownItems({
    required List<DeviceGroup?> deviceGroup,
  }) {
    List<DropdownMenuItem<int>> dropDownMenu = [];
    if (deviceGroup != null) {
      dropDownMenu = [];

      for (var _deviceGroup in deviceGroup) {
        if (_deviceGroup?.id != null) {
          dropDownMenu.add(
            DropdownMenuItem<int>(
              child: Text(_deviceGroup!.groupName!),
              value: _deviceGroup.id,
            ),
          );
        }
      }
    }
    return dropDownMenu;
  }

  Color getPlaylistColor({required Playlist playlist}) {
    String hexString = (playlist.color ?? '').replaceFirst('#', '0xff');

    // Playlist default color.
    Color _playlistColor = Colors.transparent;

    // Try to get playlist color.
    try {
      _playlistColor = Color(int.parse(hexString));
    } catch (e) {}

    return _playlistColor;
  }
}
