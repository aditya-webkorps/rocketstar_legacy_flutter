import 'dart:async';
import 'dart:math';

import 'package:boldcast_v3/model/billing/subscription.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:rxdart/subjects.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/slide_form.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/tabs_styles.dart';
import 'package:boldcast_v3/ui/widgets/badges.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_slide/tabs/slide_form/edit_slide_form.dart';
import 'package:boldcast_v3/ui/widgets/expansion_tile.dart';

class AppsTab extends StatefulWidget {
  final Function(bool, String) loading;
  final Playlist? playlist;
  final BehaviorSubject<String>? queryStream;

  AppsTab({
    required this.loading,
    required this.playlist,
    required this.queryStream,
  });

  @override
  _AppsTabState createState() => _AppsTabState();
}

class _AppsTabState extends State<AppsTab> with TickerProviderStateMixin {
  // Slide type subscription object.
  late StreamSubscription slideTypeSubscription;

  // Search querye subscription object.
  late StreamSubscription searchQuery;

  // Search query.
  String? query;

  // Slyde types.
  Map<String, List<SlideTypeFull>> types = {};

  // Localization objects.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // All tiles are expanded.
  bool expandedTiles = true;

  // Arrow animation controller object.
  late AnimationController animationController;

  // Arrow animation value.
  late Animation<double> animation;

  // Arrow animation Curve.
  final Animatable<double> curveAnimation = CurveTween(curve: Curves.linear);

  // Animation start and end values/
  final Animatable<double> angleAnimation = Tween<double>(begin: 0.0, end: pi);

  final TabsStyles _styles = TabsStyles();

  Map<String, List<SlideTypeFull>?> searchedItems = {};
  List<String> slideTypes = [];

  Subscription? _subscription =
      AppModel().accounts.billingInfoStream.value?.subscription;

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    search();
    return Column(
      children: <Widget>[
        expandAndCollapseButtons(),
        Expanded(
          child: query != null && query!.isNotEmpty
              ? ListView.builder(
                  itemCount: searchedItems.keys.length,
                  itemBuilder: (BuildContext context, int index) {
                    final List<String> keys = searchedItems.keys.toList();
                    final List<SlideTypeFull> types =
                        searchedItems[keys[index]]!;
                    return slideTypeExpansionTile(types: types);
                  },
                )
              : ListView.builder(
                  itemCount: slideTypes.length,
                  itemBuilder: (BuildContext context, int index) =>
                      slideTypeExpansionTile(
                          types: types['${slideTypes[index]}']!),
                ),
        ),
      ],
    );
  }

  void search() {
    // INitial values.
    slideTypes = types.keys.toList();
    List<SlideTypeFull>? _searchedTypes;
    Map<String, List<SlideTypeFull>?> _searchedItems = {};

    // When query is exists.
    if (query != null && query!.isNotEmpty) {
      types.forEach((typesName, types) {
        // If type name is matching query.
        if (typesName.trim().toLowerCase().contains(query!)) {
          // Get all type.
          _searchedItems[typesName] = types;
        }
        // If type name isn't matching query.
        else {
          // Get each type and checks matching type name and query.
          types.forEach((type) {
            String typeName = type.name!.toLowerCase().trim();
            if (typeName.contains(query!)) {
              _searchedTypes ??= [];
              _searchedTypes!.add(type);
            } else {
              for (var tag in type.tags!) {
                // If slide type tag is matching query.
                if (tag.toLowerCase().contains(query)) {
                  _searchedTypes ??= [];
                  _searchedTypes!.add(type);
                  break;
                }
              }
            }
          });

          if (_searchedTypes != null) {
            _searchedItems[typesName] = _searchedTypes;
            _searchedTypes = null;
          }
        }
      });
    }
    searchedItems = _searchedItems;
  }

  Widget slideItem({required SlideTypeFull type}) {
    bool needsEnable = true;

    final String? subscriptionTier = AppModel()
        .accounts
        .billingInfoStream
        .value
        ?.subscription
        ?.tier;

    if (type.requiresProfessional ?? false) {
      needsEnable = false;
      needsEnable = subscriptionTier == "professional" ||
          subscriptionTier == "enterprise";
    }

    bool isBeta = (subscriptionTier == "professional" ||
            subscriptionTier == "enterprise") &&
        (type.isBeta ?? false);

    return Stack(
      children: <Widget>[
        Opacity(
          opacity: needsEnable ? 1 : AppThemes.OPACITY_MIDDLE,
          child: InkWell(
            onTap: needsEnable
                ? () async {
                    // if (type.allowOnMobile!) {
                    // Show slide
                    showGeneralDialog(
                      context: context,
                      transitionDuration: const Duration(milliseconds: 300),
                      barrierLabel: type.hashCode.toString(),
                      barrierDismissible: true,
                      barrierColor: Theme.of(context)
                          .disabledColor
                          .withOpacity(AppThemes.OPACITY_MIDDLE),
                      pageBuilder: (BuildContext context2, anim1, anim2) =>
                          SlideFormDialog(
                        type: type,
                        playlistId: widget.playlist?.id,
                      ),
                    );
                    // } else if (!type.allowOnMobile!) {
                    //   // Show confirmation dialog.
                    //   bool accepted = await Dialogs().showConformationDialog(
                    //     description:
                    //         locals!.thisCastIsNotSupportedIntheMobileApp,
                    //     title: '',
                    //     acceptButtonName: locals!.goToBOLDcast,
                    //     denyButtonName: locals!.cancel,
                    //   );

                    //   /// If user tapped `goToBOLDcast`, open url in browser.
                    //   if (accepted) {
                    //     String url =
                    //         '${BoldcastUrls.channelEdit}${widget.playlist!.id}';

                    //     await launch(url);
                    //   }
                    // }
                  }
                : null,
            child: Container(
              height: _styles.slideTypeHeight,
              alignment: Alignment.centerLeft,
              padding: _styles.slideTypePaddingVertical,
              color: needsEnable
                  ? Colors.transparent
                  : Theme.of(context).disabledColor,
              child: Row(
                children: <Widget>[
                  Container(
                    width: _styles.slideTypeIconWidth,
                    padding: _styles.appIconhorizontalPadding,
                    child: CachedNetworkImage(
                      width: _styles.slideTypeIconWidth,
                      imageUrl: '${BoldcastUrls().baseUrl}${type.icon}',
                      httpHeaders: {'Authorization': ApiHeaders.authorization},
                    ),
                  ),
                  Text(
                    type.name!,
                    style: TextStyle(
                        color: Theme.of(context).secondaryHeaderColor),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!needsEnable) const ProBadge(),
        if (isBeta) const BetaBadge(),
      ],
    );
  }

  Widget slideTypeExpansionTile({required List<SlideTypeFull> types}) {
    return CustomExpansionTile(
      initiallyExpanded: expandedTiles,
      title: Text(
        types.first.category!,
        style: Theme.of(context)
            .primaryTextTheme
            .titleMedium
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      children: types.map((type) => slideItem(type: type)).toList(),
    );
  }

  Widget expandAndCollapseButtons() {
    String text = locals.collapseAll;
    if (!expandedTiles) text = locals.expandAll;

    return Container(
      margin: _styles.expandAndCollapseButtonsTopMargin,
      height: _styles.expandAndCollapseButtonsHeight,
      child: MaterialButton(
        onPressed: () async {
          animation.isCompleted
              ? animationController.reverse()
              : animationController.forward();
          if (mounted) setState(() => expandedTiles = !expandedTiles);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: _styles.expandAndCollapseIconHorizontalPadding,
              child: AnimatedBuilder(
                animation: animationController,
                builder: (context, child) => Transform.rotate(
                  angle: animation.value,
                  child: Icon(
                    CustomIcons.collapse,
                    color: Theme.of(context).colorScheme.secondary,
                    size: _styles.expandAndCollapseIconSize,
                  ),
                ),
              ),
            ),
            Text(text),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    slideTypeSubscription.cancel();
    searchQuery.cancel();
    super.dispose();
  }

  // Function for initialize variables and set initial values.
  void init() {
    // Listen search query.
    searchQuery = widget.queryStream!.listen((_query) {
      if (mounted) setState(() => query = _query.trim().toLowerCase());
    });

    // Listen slide type stream.
    slideTypeSubscription = AppModel()
        .slide
        .slideTypesStream
        .listen((List<SlideTypeFull?>? _types) {
      if (mounted) {
        types = {};
        _types?.forEach((_type) {
          if (_type != null) {
            if (types['${_type.category}'] == null) {
              types['${_type.category}'] = [];
            }
            types['${_type.category}']!.add(_type);
          }
        });

        setState(() {});
      }
    });

    // Initial animation controller.
    animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );

    // Combine animation objects.
    animation = animationController.drive(angleAnimation.chain(curveAnimation));
  }
}

class SlideFormDialog extends StatefulWidget {
  final SlideTypeFull? type;
  final int? padding;
  final int? playlistId;
  final Slide? slide;

  SlideFormDialog({
    this.padding,
    this.type,
    this.playlistId,
    this.slide,
  });

  @override
  _SlideFormDialogState createState() => _SlideFormDialogState();
}

class _SlideFormDialogState extends State<SlideFormDialog> {
  late double heightFactor;
  bool keyboardIsOpen = false;

  @override
  Widget build(BuildContext context) {
    heightFactor = 0.8;
    if (keyboardIsOpen) heightFactor = 0.97;

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(AppKeys.navigatorKey.currentState!.overlay!.context)
              .requestFocus(FocusNode());
        },
        child: Container(
          alignment: Alignment.center,
          child: Stack(
            children: <Widget>[
              Align(
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.decelerate,
                  padding: widget.padding as EdgeInsetsGeometry? ??
                      EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context)
                            .colorScheme.secondary
                            .withOpacity(AppThemes.OPACITY_MIDDLE),
                        spreadRadius: 2,
                        blurRadius: 10,
                      )
                    ],
                  ),
                  height: MediaQuery.of(context).size.height * heightFactor,
                  width: MediaQuery.of(context).size.width * 0.91,
                  child: widget.slide != null
                      ? EditSlideForm(
                          slide: widget.slide,
                          type: widget.type,
                          playlistId: widget.playlistId,
                          keyboardIsOpen: (bool value) {
                            if (value != keyboardIsOpen && mounted) {
                              setState(() {
                                keyboardIsOpen = value;
                              });
                            }
                          })
                      : SlideForm(
                          type: widget.type,
                          playlistId: widget.playlistId,
                          keyboardIsOpen: (bool value) {
                            if (value != keyboardIsOpen && mounted)
                              setState(() {
                                keyboardIsOpen = value;
                              });
                          }),
                ),
              ),
              Align(
                alignment: Alignment(0, 0.92),
                child: Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColorDark,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    highlightColor: Theme.of(context)
                        .primaryColorDark
                        .withOpacity(AppThemes.OPACITY_MIDDLE),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
