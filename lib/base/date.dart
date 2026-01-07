import 'package:intl/intl.dart';

class DateHelper {
  static final DateFormat mmmd = DateFormat('MMM d');
  static final DateFormat weekday = DateFormat('EEEE');
  static final DateFormat monthAndDay = DateFormat('MMM d');
  static final DateFormat mmddyyyyWithJM = DateFormat('MM/dd/yyyy').add_jm();
  static final DateFormat mmddyyy = DateFormat('MM/dd/yyyy');
  static final DateFormat ddmmyyyy = DateFormat('dd/MM/yyyy');
  static final DateFormat yMMMMd = DateFormat('yMMMMd', 'en_US').add_jm();
  static final DateFormat yMd = DateFormat.yMd().add_jm();
  static const int dayWithSeconds = 24 * 60 * 60;
  static const int dayWithMilliseconds = 24 * 60 * 60 * 1000;
  static const int hourWithSeconds = 60 * 60;
  static const int hourWithMilliseconds = 60 * 60 * 100;
  static const int minuteWithMilliseconds = 60 * 100;
  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
  static const List<String> hours = [
    '00:00',
    '02:00',
    '04:00',
    '06:00',
    '08:00',
    '10:00',
    '12:00',
    '14:00',
    '16:00',
    '18:00',
    '20:00',
    '22:00',
  ];
}
