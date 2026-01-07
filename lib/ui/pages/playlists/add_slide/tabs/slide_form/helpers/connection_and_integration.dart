import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/OAuth_connection.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';

mixin ConnectionsAndIntegrations {
  ///
  /// [getConnectonInfo] function gets connections,
  /// by checking `field` and `type`, then returns
  /// connection object and field's as `Map`.
  ///
  /// Function gets 2 arguments:
  ///   * `required Map field`,
  ///   * `required SlideTypeFull? type`,
  ///
  Map<dynamic, String> getConnectonInfo({
    required Map field,
    required SlideTypeFull? type,
  }) {
    // Get connection.
    OAuthConnection? connection =
        AppModel().workspaces.connections.value;

    // Get worskpace integrations.
    List<WorkspaceIntegration?> integrations =
        AppModel().integrations.integrationsStream.value ?? [];

    Map<dynamic, String> _info = {};
    List _currentConnections = connection?.values[field['key']] ?? [];

    if (field['key'] == 'aws') {
      _currentConnections = integrations
          .where((element) => element?.type == field['key'])
          .toList();
    }

    for (var _connection in _currentConnections) {
      if (_connection is WorkspaceIntegration && _connection.name != null)
        _info[_connection.id] = _connection.name!;
      if (_connection is Map) _info[_connection['id']] = _connection['name'];
    }

    return _info;
  }
}
