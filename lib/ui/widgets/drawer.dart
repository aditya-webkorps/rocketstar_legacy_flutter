import 'dart:async';

import 'package:boldcast_v3/model/billing/billing_info.dart';
import 'package:boldcast_v3/ui/widgets/badges.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/widgets/drawer_styles.dart';

class DrawerMenu extends StatefulWidget {
  @override
  _DrawerMenuState createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  final DrawerStyles _styles = DrawerStyles();
  final List<List<String>> titles = [
    [AppModel().ui.homePage],
    [AppModel().ui.channelsPage],
    [AppModel().ui.playersPage, AppModel().ui.schedulesPage],
    [AppModel().ui.streamsPage, AppModel().ui.recipientsPage],
    [AppModel().ui.contentPage],
    [AppModel().ui.integrationsPage],
  ];

  final List<List<String?>> routes = [
    [AppRoutes.home],
    [AppRoutes.playlists],
    [AppModel().ui.playersPage, AppRoutes.schedules],
    [AppRoutes.streams, AppRoutes.recipients],
    [AppRoutes.content],
    [AppRoutes.integrations],
  ];

  final Map<String, List<IconData>> icons = {
    AppModel().ui.homePage: [CustomIcons.home],
    AppModel().ui.channelsPage: [CustomIcons.playlist],
    AppModel().ui.digitalSignage: [
      CustomIcons.device,
      CustomIcons.time_table,
    ],
    AppModel().ui.streamsGroup: [CustomIcons.stream, CustomIcons.recipient],
    AppModel().ui.contentPage: [CustomIcons.upload],
    AppModel().ui.integrationsPage: [CustomIcons.integrations],
  };

  BillingInfo? _billingInfo;
  StreamSubscription? _billingInfoStream;

  @override
  void initState() {
    _billingInfoStream = AppModel().accounts.billingInfoStream.listen((_) {
      if (mounted) setState(() => _billingInfo = _);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        right: false,
        left: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            header(),
            account(),
            Expanded(
              child: ListView.builder(
                itemCount: titles.length,
                itemBuilder: (BuildContext context, int index) {
                  return _Tiles(
                    billingInfo: _billingInfo,
                    titles: titles,
                    routes: routes,
                    onButtonPressed: _onButtonPressed,
                    icons: icons.values.toList(),
                    position: index,
                    title: icons.keys.toList()[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: <Widget>[
        icon(),
        Expanded(
          child: Container(
            margin: _styles.iconsMarginLeft,
            child: Image.asset(AppImages.boldcastLogoBlack),
          ),
        )
      ],
    );
  }

  Widget account() {
    return Container(
      height: _styles.accountNameHeight,
      margin: _styles.iconsMarginLeft,
      alignment: Alignment.centerLeft,
      child: Text(
        AppModel().accounts.selectedAccount != null
            ? AppModel().accounts.selectedAccount!.accountName!
            : '',
        style: Theme.of(context)
            .primaryTextTheme
            .labelLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
    );
  }

  Future<void> _onButtonPressed(String title) async {
    if (Scaffold.hasDrawer(context)) Navigator.of(context).pop();

    if (AppModel().ui.page == ModalRoute.of(context)!.settings.name &&
        AppModel().ui.page.split('/').join() == title.toLowerCase()) {
      return;
    }
    switch (title) {
      case 'Home':
        AppModel().ui.changePage(removeAll: true);
        await Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
        break;
      case "Recipients":
        AppModel().ui.changePage(newPage: AppRoutes.recipients);
        await Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.recipients, (_) {
          if (_.settings.name == AppRoutes.home) {
            AppModel().ui.changePage(removeAll: true);
            return true;
          }
          return false;
        });
        AppModel()
            .ui
            .changePage(remove: true, currentPage: AppRoutes.recipients);
        break;
      case "Streams":
        AppModel().ui.changePage(newPage: AppRoutes.streams);
        await Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.streams,
            (_) {
          if (_.settings.name == AppRoutes.home) {
            AppModel().ui.changePage(removeAll: true);
            return true;
          }
          return false;
        });
        AppModel().ui.changePage(remove: true, currentPage: AppRoutes.streams);
        break;
      case 'Schedules':
        AppModel().ui.changePage(newPage: AppRoutes.schedules);
        await Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.schedules,
            (_) {
          if (_.settings.name == AppRoutes.home) {
            AppModel().ui.changePage(removeAll: true);
            return true;
          }
          return false;
        });
        AppModel()
            .ui
            .changePage(remove: true, currentPage: AppRoutes.schedules);
        break;
      case 'Players':
        AppModel().ui.changePage(newPage: AppRoutes.players);
        await Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.players,
          (_) {
            if (_.settings.name == AppRoutes.home) {
              AppModel().ui.changePage(removeAll: true);
              return true;
            }
            return false;
          },
        );
        AppModel().ui.changePage(remove: true, currentPage: AppRoutes.players);
        break;
      case 'Channels':
        AppModel().ui.changePage(newPage: AppRoutes.playlists);
        await Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.playlists,
          (_) {
            if (_.settings.name == AppRoutes.home) {
              AppModel().ui.changePage(removeAll: true);
              return true;
            }
            return false;
          },
        );
        AppModel()
            .ui
            .changePage(remove: true, currentPage: AppRoutes.playlists);
        break;
      case 'Content':
        AppModel().ui.changePage(newPage: AppRoutes.content);
        await Navigator.of(context).pushAndRemoveUntil(
          AppRoutes.contentPage(selectable: false),
          (_) {
            if (_.settings.name == AppRoutes.home) {
              AppModel().ui.changePage(removeAll: true);
              return true;
            }
            return false;
          },
        );
        AppModel().ui.changePage(remove: true, currentPage: AppRoutes.content);
        break;
      case 'Integrations':
        AppModel().ui.changePage(newPage: AppRoutes.integrations);
        await Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.integrations, (_) {
          if (_.settings.name == AppRoutes.home) {
            AppModel().ui.changePage(removeAll: true);
            return true;
          }
          return false;
        });
        AppModel()
            .ui
            .changePage(remove: true, currentPage: AppRoutes.integrations);
        break;
    }
  }

  Widget icon() {
    return Container(
      margin: _styles.menuIconMarginLeft,
      child: IconButton(
        iconSize: _styles.menuIconSize,
        icon: Icon(
          CustomIcons.menu_right,
          color: Theme.of(context).primaryColorDark,
        ),
        onPressed: () {
          if (Scaffold.hasDrawer(context)) Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  void dispose() {
    _billingInfoStream?.cancel();
    super.dispose();
  }
}

class _Tiles extends StatefulWidget {
  final List<List<String>> titles;
  final List<List<String?>> routes;
  final List<List<IconData>> icons;
  final BillingInfo? billingInfo;
  final Function(String) onButtonPressed;
  final int position;
  final String title;

  _Tiles({
    Key? key,
    required this.titles,
    required this.routes,
    required this.icons,
    required this.billingInfo,
    required this.onButtonPressed,
    required this.position,
    required this.title,
  }) : super(key: key);

  @override
  __TilesState createState() => __TilesState();
}

class __TilesState extends State<_Tiles> {
  @override
  Widget build(BuildContext context) {
    bool _expanded = AppModel().ui.getGroupOpeningState(widget.title);
    if (widget.titles[widget.position].length == 1) {
      return _Tile(
        billingInfo: widget.billingInfo,
        title: widget.titles[widget.position].first,
        route: widget.routes[widget.position].first,
        onButtonPressed: () =>
            widget.onButtonPressed(widget.titles[widget.position].first),
        icon: widget.icons[widget.position].first,
      );
    } else if (widget.titles[widget.position].length > 1) {
      return ExpansionTile(
        initiallyExpanded: _expanded,
        backgroundColor:
            Theme.of(context).disabledColor.withOpacity(AppThemes.OPACITY_LOW),
        tilePadding: DrawerStyles().menuIconMarginRight,
        onExpansionChanged: (_) => setState(
            () => AppModel().ui.changeGroupOpeningState(_, widget.titles[widget.position].first)),
        title: Row(
          children: [
            Container(
              margin: DrawerStyles().pageIconPadding,
              child: Icon(
                widget.icons[widget.position].first,
                size: DrawerStyles().iconsSize,
                color: _expanded
                    ? Theme.of(context).primaryColorLight
                    : Theme.of(context).secondaryHeaderColor,
              ),
            ),
            Text(
              widget.titles[widget.position].first,
              textAlign: TextAlign.start,
              style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    color: _expanded
                        ? Theme.of(context).primaryColorLight
                        : Theme.of(context).secondaryHeaderColor,
                  ),
            ),
          ],
        ),
        children: List.generate(
          widget.titles[widget.position].length,
          (index) => _Tile(
            billingInfo: widget.billingInfo,
            title: widget.titles[widget.position][index],
            route: widget.routes[widget.position][index],
            onButtonPressed: () =>
                widget.onButtonPressed(widget.titles[widget.position][index]),
            icon: widget.icons[widget.position][index],
          ),
        ),
      );
    }

    return Container();
  }
}

class _Tile extends StatelessWidget {
  final String title;
  final String? route;
  final dynamic icon;
  final DrawerStyles _styles = DrawerStyles();
  final BillingInfo? billingInfo;
  final Function() onButtonPressed;

  _Tile({
    Key? key,
    required this.title,
    required this.route,
    required this.icon,
    required this.billingInfo,
    required this.onButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget _iconWidget = Container(
      margin: _styles.pageIconPadding,
      child: Icon(
        icon,
        size: _styles.iconsSize,
        color: AppModel().ui.page.split('/').join() == title.toLowerCase()
            ? Theme.of(context).primaryColorDark
            : Theme.of(context).secondaryHeaderColor,
      ),
    );

    Color _tileColor = Theme.of(context).secondaryHeaderColor;
    if (AppModel().ui.page.split('/').join() == title.toLowerCase()) {
      _tileColor = Theme.of(context).primaryColorDark;
    }

    bool needsEnable = false;
    bool _hasSubscribed = billingInfo?.subscription?.id == 3 ||
        billingInfo?.subscription?.id == 4;

    List<String> _disablePages = [
      AppModel().ui.streamsPage,
      AppModel().ui.schedulesPage,
      AppModel().ui.recipientsPage,
    ];
    needsEnable = _hasSubscribed;

    if (!_disablePages.contains(title)) needsEnable = true;

    return Opacity(
      opacity: needsEnable ? 1 : AppThemes.OPACITY_MIDDLE,
      child: Stack(
        children: <Widget>[
          TextButton(
            style: TextButton.styleFrom(
              padding: _styles.tilePadding,
              foregroundColor: needsEnable ? null : Theme.of(context).disabledColor,
            ),
            child: Row(
              children: [
                _iconWidget,
                Text(
                  title,
                  style: Theme.of(context)
                      .primaryTextTheme
                      .titleLarge
                      ?.copyWith(color: _tileColor),
                ),
              ],
            ),
            onPressed: needsEnable ? () => onButtonPressed() : null,
          ),
          if (!needsEnable) const StarBadge(),
        ],
      ),
    );
  }
}
