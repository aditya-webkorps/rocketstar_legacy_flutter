import 'package:boldcast_v3/model/location.dart';
import 'package:boldcast_v3/model/recipient/recipient_brief.dart';

class NotificationReadConfirmation {
  int? id;
  bool? hasRead;
  bool? hasReceived;
  num? receivedTimestamp;
  num? readTimestamp;
  List? responseJSON;
  Location? notification;
  RecipientBrief? recipient;

  NotificationReadConfirmation({
    this.id,
    this.hasRead,
    this.hasReceived,
    this.notification,
    this.readTimestamp,
    this.recipient,
    this.receivedTimestamp,
    this.responseJSON,
  });

  /// Creates NotificationReadConfirmation object from given Map object
  NotificationReadConfirmation.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    hasRead = map['hasRead'];
    hasReceived = map['hasReceived'];
    readTimestamp = map['readTimestamp'];
    receivedTimestamp = map['receivedTimestamp'];
    responseJSON = map['responseJSON'];
    notification = Location.fromMap(map['notification']);
    recipient = RecipientBrief.fromMap(map['recipient']);
  }
}
