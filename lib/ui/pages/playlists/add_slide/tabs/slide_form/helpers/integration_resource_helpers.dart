import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/cached_OAuth_resources.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/connection_and_integration.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/dropdown_generator.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/integration_requests.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/helpers/to_next_field.dart';

class OAuthIntegrationHelper
    with
        DropdownGenerator,
        IntegrationRequests,
        CachedOAuthResources,
        ConnectionsAndIntegrations {
  final ToNextField _toNextField = ToNextField();
  
  Map? getNext({required Map field, required SlideTypeFull? type, Map<String, String> selectedValues = const {}}) {
    return _toNextField.getNext(field: field, type: type, selectedValues: selectedValues);
  }
  
  String? getNextFieldUrl({required Map field, required SlideTypeFull? type, required Map<String, String> selectedValues, String? initialUrl}) {
    return _toNextField.getNextFieldUrl(field: field, type: type, selectedValues: selectedValues, initialUrl: initialUrl);
  }
}
