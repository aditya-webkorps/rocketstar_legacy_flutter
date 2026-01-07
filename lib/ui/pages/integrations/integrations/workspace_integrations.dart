import 'dart:async';

import 'package:boldcast_v3/model/OAuth_connection_item.dart';
import 'package:boldcast_v3/ui/widgets/no_items/no_items.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/workspace_integration.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/workspace_integration_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_tile.dart';

class Integrations extends StatefulWidget {
  final BehaviorSubject<String?> searchStream;

  Integrations({required this.searchStream});

  @override
  _IntegrationsPageState createState() => _IntegrationsPageState();
}

class _IntegrationsPageState extends State<Integrations> {
  bool isLoading = false;
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  late StreamSubscription integrationsStreamSubscription;
  late StreamSubscription connectionsStreamSubscription;

  List<WorkspaceIntegration?> integrations = [];
  List<OAuthConnectionItem?> connections = [];
  final WorkspaceIntegrationStyles _styles = WorkspaceIntegrationStyles();

  @override
  void initState() {
    widget.searchStream.listen(onSearch);

    integrationsStreamSubscription =
        AppModel().integrations.integrationsStream.listen((_data) {
      integrations = _data;
      if (mounted) setState(() {});
      if (widget.searchStream.value?.isNotEmpty ?? false) {
        onSearch(widget.searchStream.value);
      }
    });
    connectionsStreamSubscription =
        AppModel().workspaces.oauthConnections.listen((_data) {
      connections = _data ?? [];
      if (mounted) setState(() {});
      if (widget.searchStream.value?.isNotEmpty ?? false) {
        onSearch(widget.searchStream.value);
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        body(),
        if (isLoading) Dialogs().showLoading(),
      ],
    );
  }

  Widget body() {
    _styles.gridViewCrossAxisCount = _styles.gridViewCrossAxisMinCount;
    _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMaxRatio;
    if (AppModel().ui.deviceIsIpad) {
      _styles.gridViewCrossAxisCount = _styles.gridViewCrossAxisMaxCount;
      _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMinRatio;
      if (MediaQuery.of(context).orientation == Orientation.landscape) {
        _styles.gridViewChildAspectRatio = _styles.gridViewChildAspectMaxRatio;
      }
    }
    String _title = locals.itLooksLikeYouDontHaveAnyItemsInYourWorkspaces;
    _title = _title.replaceFirst('%%%', locals.integrations);
    String _subtitle = locals.wantSomeHelpSettingUpYourFirstItem;
    _subtitle = _subtitle.replaceFirst('%%%', locals.integration);

    int _itemsCount = connections.length + integrations.length;
    return _itemsCount > 0
        ? GridView.builder(
            itemCount: _itemsCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _styles.gridViewCrossAxisCount,
              childAspectRatio: _styles.gridViewChildAspectRatio,
            ),
            itemBuilder: (BuildContext context, int index) {
              WorkspaceIntegration? _integration;
              OAuthConnectionItem? _connection;
              ValueKey _key = ValueKey("$index");

              if (connections.length > index) {
                _connection = connections[index];
                _key = ValueKey('${_connection?.id}_${_connection?.name}');
              } else {
                int _integrationIndex = index - connections.length;
                if (integrations.length > _integrationIndex) {
                  _integration = integrations[_integrationIndex];
                  _key = ValueKey('${_integration?.id}_${_integration?.name}');
                }
              }
              return Container(
                key: _key,
                child: IntegrationTile(
                  integration: _integration,
                  connection: _connection,
                  isLoading: loadingFunction,
                ),
              );
            })
        : NoItems(title: _title, subtitle: _subtitle);
  }

  void loadingFunction(bool _loadingValue) {
    if (mounted) setState(() => isLoading = _loadingValue);
  }

  void onSearch(String? query) {
    query = query?.toLowerCase().trim() ?? '';

    // If query is empty, get all connections and integrations.
    if (query.isEmpty) {
      connections =
          AppModel().workspaces.oauthConnections.value ?? [];
      integrations =
          AppModel().integrations.integrationsStream.value ?? [];
      setState(() {});
      return;
    }

    // Try find matching connection.
    List<OAuthConnectionItem?> _connections = [];
    AppModel().workspaces.oauthConnections.value?.forEach((item) {
      bool _nameMatch = (item?.name?.toLowerCase() ?? '').contains(query!);
      bool _typeMatch = (item?.type?.toLowerCase() ?? '').contains(query);
      if (_nameMatch || _typeMatch) _connections.add(item);
    });
    connections = _connections;

    // Try find matching integrations.
    List<WorkspaceIntegration?> _integrations = [];
    AppModel()
        .integrations
        .integrationsStream
        .value
        .forEach((item) {
      bool _nameMatch = (item?.name?.toLowerCase() ?? '').contains(query!);
      bool _typeMatch = (item?.type?.toLowerCase() ?? '').contains(query);
      if (_nameMatch || _typeMatch) _integrations.add(item);
    });
    integrations = _integrations;

    setState(() {});
  }

  @override
  void dispose() {
    widget.searchStream.close();
    integrationsStreamSubscription.cancel();
    connectionsStreamSubscription.cancel();
    super.dispose();
  }
}
