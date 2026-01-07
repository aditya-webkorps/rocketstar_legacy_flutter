class SystemMessages {
  int? id;
  int? priority;
  double? displayDate;
  String? title;
  String? message;
  MessageType? type;
  late bool read;

  SystemMessages({
    this.id,
    this.priority,
    this.displayDate,
    this.title,
    this.message,
    this.type,
    this.read = true,
  });

  SystemMessages.fromMap(Map<String, dynamic> map) {
    id = map['id'];
    priority = map['priority'];
    displayDate = map['displayDate'];
    title = map['title'];
    message = map['message'];
    type = MessageType.fromMap(map['type']);
    read = map['read'] ?? true;
  }
}

class MessageType {
  int? id;
  String? typeName;

  MessageType({this.id, this.typeName});
  MessageType.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        typeName = map['typeName'];
}

enum TypeName {
  info,
  newFeatures,
  urgent,
  maintenance,
}

const String TypeName_info = 'Info';
const String TypeName_newFeatures = 'New Features';
const String TypeName_urgent = 'Urgent';
const String TypeName_maintenance = 'Maintenance';
