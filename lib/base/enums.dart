/// User Status
enum UserStatus { Checking, LogedIn, NotAuthorized }

/// Playlist action types.
enum PlaylistActionType { Create, Edit }

/// Content types.
enum ContentType { File, Folder }

// Auth modes.
enum AuthMode { SigUp, LogIn }

/// Input field types.
enum InputFieldType {
  number,
  text,
  asset,
  date,
  color,
  oauth,
  textarea,
  email,
  select,
  oauthMultiselect
}

const String InputFieldType_Text = 'text';
const String InputFieldType_Select = 'select';
const String InputFieldType_Select_Steps = 'select-steps';
const String InputFieldType_Select_Channel = 'select-channel';
const String InputFieldType_OAuth = 'oauth';
const String InputFieldType_Number = 'number';
const String InputFieldType_Date = 'date';
const String InputFieldType_Time = 'time';
const String InputFieldType_Asset = 'asset';
const String InputFieldType_Color = 'color';
const String InputFieldType_Textarea = 'textarea';
const String InputFieldType_Email = 'email';
const String InputFieldType_Checkbox = 'checkbox';
const String InputFieldType_ClientToken = "clienttoken";
const String InputFieldType_OAuthResource = "oauth-resource";
const String InputFieldType_OAuthResourceMultiselect =
    "oauth-resource-multiselect";
const String InputFieldType_OAuthResourceSearch = "oauth-resource-search";

const PLAYLIST = 'playlist';
const TEMPLATE = 'template';

enum SlideFormActionType { Add, Edit }
enum NotificationDeliveryType { Scheduled, Delivered, Repeating }
