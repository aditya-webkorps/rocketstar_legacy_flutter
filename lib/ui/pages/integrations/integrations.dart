import 'package:boldcast_v3/ui/widgets/fab.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/pages/integrations/integration_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/workspace_integrations.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/list_integrations.dart';

class IntegrationsPage extends StatefulWidget {
  @override
  _IntegrationsPageState createState() => _IntegrationsPageState();
}

class _IntegrationsPageState extends State<IntegrationsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  final TextEditingController searchController = TextEditingController();
  final BehaviorSubject<String?> searchStream = BehaviorSubject<String?>();
  final IntegrationStyles _styles = IntegrationStyles();
  bool isLoading = false;

  @override
  void initState() {
    searchController.addListener(searchlistener);
    AppModel().integrations.getWorkspaceIntegrations();
    AppModel().integrations.getIntegrationTypes();
    AppModel().workspaces.getConnections();
    AppModel().ui.changePage(newPage: AppRoutes.integrations);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        key: _scaffoldKey,
        drawer: DrawerMenu(),
        floatingActionButton: AddButton(
          onPressed: () =>
              Dialogs().showMainDialog(content: ListNewIntegrations()),
        ),
        endDrawer: EndDrawer(),
        appBar: appBar(),
        body: Stack(
          children: [
            Integrations(searchStream: searchStream),
            if (isLoading) Dialogs().showLoading(),
          ],
        ),
      );

  PreferredSize appBar() {
    return PreferredSize(
      preferredSize: Size(
        MediaQuery.of(context).size.width,
        _styles.appbarPreferredSize,
      ),
      child: TopBar(
        showBackButton: false,
        child: TextField(
          style: Theme.of(context)
              .primaryTextTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
          autocorrect: false,
          decoration: InputDecoration(
              border: InputBorder.none,
              hintText: AppLocalizations().searchRecipient,
              hintStyle: Theme.of(context).primaryTextTheme.bodySmall?.copyWith(
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
              prefixIcon: Icon(Icons.search, color: Colors.white)),
          controller: searchController,
          onChanged: (_) {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  Widget topBar() {
    return TopBar(
      child: TextField(
        style: Theme.of(context)
            .primaryTextTheme
            .bodySmall
            ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
        decoration: InputDecoration(
            border: InputBorder.none,
            hintText: locals.searchPlayers,
            hintStyle: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
            prefixIcon: Icon(Icons.search, color: Colors.white)),
        controller: null,
        onChanged: (_) {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  void loadingFunction(bool value) {
    if (mounted) setState(() => isLoading = value);
  }

  @override
  void dispose() {
    searchStream.close();
    searchController.removeListener(searchlistener);
    searchController.dispose();
    super.dispose();
  }

  void searchlistener() => searchStream.sink.add(searchController.text);
}
