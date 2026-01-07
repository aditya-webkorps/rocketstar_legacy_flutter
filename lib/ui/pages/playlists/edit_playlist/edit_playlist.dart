import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:boldcast_v3/api/users/users.dart';
import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/playlist_template.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/user_favorite.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/tags/playlist_tags.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:boldcast_v3/ui/widgets/reorderable_list_view.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/draggable_slide_tile.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/edit_playlist_styles.dart';

class EditPlaylistPage extends StatefulWidget {
  final Playlist? playlist;

  EditPlaylistPage({required this.playlist});

  @override
  _EditPlaylistPageState createState() =>
      _EditPlaylistPageState(playlist: playlist);
}

class _EditPlaylistPageState extends State<EditPlaylistPage> {
  _EditPlaylistPageState({required this.playlist});
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Loading status.
  bool isLoading = false;

  // Text field controllers.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  StreamSubscription? favoritePlaylistStreamSubscription;
  StreamSubscription? playlistStreamSubscription;

  // Templates list.
  List<PlaylistTemplate> templates = [];

  // Favorites list.
  List<UserFavorite<Playlist>> favorites = [];

  // Button decoration.
  BoxDecoration? circleButtonBoxDecoration;

  // Scroll controller objects.
  final ScrollController scrollController = ScrollController();
  final ScrollController reorderableScrollController = ScrollController();
  final EditPlaylistStyles _styles = EditPlaylistStyles();

  // Slides list.
  List<Slide> slides = [];

  List<Map<String, int?>> slidesOrdering = [];

  List<Map<String, int?>> slidesInitialOrdering = [];

  bool slidesShuffled = false;
  bool formIsValid = false;
  bool playlistIsFavorite = false;
  bool isLocked = false;
  List<GlobalKey> slideKeys = [];

  // Form key.
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  Playlist? playlist;

  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      endDrawer: EndDrawer(),
      appBar: PreferredSize(
        preferredSize:
            Size(MediaQuery.of(context).size.width, _styles.appbarHeight),
        child: TopBar(title: locals.playlistDetails),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: Stack(
          children: <Widget>[
            NestedScrollView(
              controller: scrollController,
              headerSliverBuilder: (BuildContext context, bool value) {
                return [
                  SliverAppBar(
                    backgroundColor: Colors.transparent,
                    automaticallyImplyLeading: false,
                    actions: <Widget>[Container()],
                    bottom: PreferredSize(
                      preferredSize: Size(
                        MediaQuery.of(context).size.width,
                        _styles.sliverAppBarHeight,
                      ),
                      child: playlistWidget(),
                    ),
                  ),
                ];
              },
              body: slidesWidget(),
            ),
            if (isLoading) Dialogs().showLoading(),
          ],
        ),
      ),
    );
  }

  Future<void> getPlaylist() async {
    if (mounted) setState(() => isLoading = true);
    // await AppModel().playlist.getPlaylist(playlistId: widget.playlist.id);
    await AppModel().playlist.getPlaylistsByWorkspaceId();
    if (mounted) setState(() => isLoading = false);
  }

  Widget slidesWidget() {
    return Container(
      margin:
          EdgeInsets.symmetric(vertical: _styles.slideSectionVerticalMargin),
      child: Column(
        children: <Widget>[
          _time(),
          _slideButtons(),
          _slides(),
        ],
      ),
    );
  }

  Widget _slides() {
    return Expanded(
      child: CustomReorderableListView(
        controller: reorderableScrollController,
        disableDragging: isLocked,
        physics: AlwaysScrollableScrollPhysics(),
        onReorder: (int oldIndex, int newIndex) {
          if (newIndex > oldIndex) newIndex--;

          // Selected slide.
          Slide slide = slides[oldIndex];

          // Remove old index.
          slides.removeAt(oldIndex);

          // Indert new index.
          slides.insert(newIndex, slide);

          // Emptying order numbers.
          slidesOrdering = [];

          slides.forEach((slide) {
            // Get index.
            int index = slides.indexOf(slide);

            // Added reordered slide into reorder object.
            slidesOrdering.add({"id": slide.id, "positionNumber": index});
          });

          // Reorder slides
          AppModel().slide.reorderSlides(reorderedData: slidesOrdering);
          if (mounted) {
            // Change state.
            setState(() {});
          }
        },
        children: List.generate(
          slides.length,
          (int index) => Container(
            child: DraggableSlideTile(
              slide: slides[index],
              playlistId: playlist!.id,
              playlistPlayerKey: playlist!.urlPlayerKey,
              isLoading: (bool _status) {
                if (mounted)
                  setState(() {
                    isLoading = _status;
                  });
              },
            ),
            key: slideKeys[index],
          ),
        ),
      ),
    );
  }

  Widget _slideButtons() {
    return Container(
      margin:
          EdgeInsets.symmetric(vertical: _styles.slideButtonsMarginVertical),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _favoriteButton(),
          _lockButton(),
          _previewButton(),
        ],
      ),
    );
  }

  Widget _lockButton() {
    final Icon lockOpen =
        Icon(Icons.lock_open, color: Theme.of(context).disabledColor);
    final Icon lock =
        Icon(Icons.lock, color: Theme.of(context).scaffoldBackgroundColor);
    return Container(
      decoration: BoxDecoration(
        color: isLocked
            ? Theme.of(context).primaryColor
            : Theme.of(context).scaffoldBackgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          width: _styles.slideSectionButtonBorderWidth,
          color: isLocked
              ? Theme.of(context)
                  .scaffoldBackgroundColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE)
              : Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_MIDDLE),
        ),
      ),
      child: IconButton(
        alignment: Alignment.center,
        constraints: _styles.lockButtonconstraints,
        splashRadius: _styles.lockButtonSplashRadius,
        icon: isLocked ? lock : lockOpen,
        color: isLocked
            ? Theme.of(context).primaryColor
            : Theme.of(context).scaffoldBackgroundColor,
        onPressed: () {
          AppModel()
              .playlist
              .lockPlaylist(playlistId: playlist!.id, isLocked: !isLocked);
          isLocked = !isLocked;
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _favoriteButton() {
    Color buttonBorderColor = Theme.of(context).secondaryHeaderColor;
    Color buttonColor = Theme.of(context).scaffoldBackgroundColor;

    if (playlistIsFavorite) {
      buttonBorderColor = Theme.of(context).scaffoldBackgroundColor;
      buttonColor = Theme.of(context).primaryColorDark;
    }

    double screenWidth = MediaQuery.of(GlobalContext.context).size.width;
    bool enableColumnView = screenWidth < DynamicSize.smallScreenWidth;

    String buttonText = '';
    if (!enableColumnView) buttonText = locals.favorite;

    return Container(
      height: _styles.outlineButtonsHeight,
      margin: EdgeInsets.symmetric(
          horizontal: _styles.toolButtonsPaddingHorizontal),
      decoration: BoxDecoration(
          color: buttonColor,
          borderRadius:
              BorderRadius.circular(_styles.slideSectionButtonBorderRadius)),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(_styles.slideSectionButtonBorderRadius),
          ),
          side: BorderSide(
            width: _styles.slideSectionButtonBorderWidth,
            color: buttonBorderColor.withOpacity(AppThemes.OPACITY_MIDDLE),
          ),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
              vertical: _styles.slideSectionButtonPaddingVertical),
          child: Row(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(
                    right: _styles.slideSectionButtonIconPaddingRight),
                child: Icon(
                  CustomIcons.like,
                  color: buttonBorderColor,
                ),
              ),
              Text(
                buttonText,
                style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
                    color: buttonBorderColor,
                    fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
              ),
            ],
          ),
        ),
        onPressed: () {
          // If playlist alredy favorite
          if (playlistIsFavorite) {
            // Remove slide from favorites.
            AppModel()
                .playlist
                .deletePlaylistFromFavorites(playlistId: playlist!.id);
          } else if (!playlistIsFavorite) {
            // Add slide to favorites.
            AppModel()
                .playlist
                .addPlaylistToFavorites(resourceId: playlist!.id);
          }
          if (mounted)
            setState(() {
              playlistIsFavorite = !playlistIsFavorite;
            });
        },
      ),
    );
  }

  Widget _previewButton() {
    Color buttonColor = Theme.of(context).secondaryHeaderColor;
    double screenWidth = MediaQuery.of(GlobalContext.context).size.width;
    bool enableColumnView = screenWidth < DynamicSize.smallScreenWidth;

    String buttonText = '';
    if (!enableColumnView) buttonText = locals.preview;

    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: _styles.toolButtonsPaddingHorizontal),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(_styles.slideSectionButtonBorderRadius),
          ),
          side: BorderSide(
            width: _styles.slideSectionButtonBorderWidth,
            color: buttonColor.withOpacity(AppThemes.OPACITY_MIDDLE),
          ),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
              vertical: _styles.slideSectionButtonPaddingVertical),
          child: Row(
            children: <Widget>[
              Container(
                padding: EdgeInsets.only(
                    right: _styles.slideSectionButtonIconPaddingRight),
                child: Icon(
                  CustomIcons.preview,
                  color: buttonColor,
                ),
              ),
              Text(
                buttonText,
                style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
                    color: buttonColor,
                    fontWeight: AppThemes.FONTWEIGHT_MEDIUM),
              ),
            ],
          ),
        ),
        onPressed: () async {
          String url = '${BoldcastUrls().playerUrl}${playlist!.urlPlayerKey}';
          UsersResponse<String> data = await AppModel().auth.getToken();
          if (data.error?.message == null &&
              (data.response?.trim().isNotEmpty ?? false)) {
            url += '?token=${data.response}';
          }
          await launch(
            url,
            headers: {"Authorization": ApiHeaders.authorization},
            forceSafariVC: false,
            forceWebView: false,
            enableJavaScript: true,
          );
        },
      ),
    );
  }

  Widget _time() {
    final String playlistDuration =
        AppModel().playlist.playlistDuration(playlist: playlist);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          '${locals.totalTime}:  ',
          style: Theme.of(context).primaryTextTheme.headlineLarge?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
              color: Theme.of(context)
                  .secondaryHeaderColor
                  .withOpacity(AppThemes.OPACITY_HIGH)),
        ),
        Text(
          playlistDuration,
          style: Theme.of(context).primaryTextTheme.headlineLarge?.copyWith(
                color: Theme.of(context).primaryColorDark,
                fontWeight: AppThemes.FONTWEIGHT_BOLD,
              ),
        ),
      ],
    );
  }

  Widget playlistWidget() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context)
                .disabledColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
            blurRadius: _styles.circleButtonsBlurRadius,
            spreadRadius: _styles.circleButtonsSpreadRadius,
            offset: _styles.circleButtonsOffset,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _backToChannelsButton(),
          _name(),
          _description(),
          _tools(),
        ],
      ),
    );
  }

  Widget _backToChannelsButton() {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          if (AppModel().ui.routes.length > 1 &&
              AppModel().ui.routes[AppModel().ui.routes.length - 2] ==
                  AppRoutes.playlists) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushNamed(AppRoutes.playlists);
          }
        },
        child: Padding(
          padding: EdgeInsets.only(
            top: _styles.backToChannelsBottonPaddingHorizontal,
            bottom: _styles.backToChannelsBottonPaddingHorizontal,
            right: _styles.backToChannelsBottonPaddingRight,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.arrow_back_ios,
                  size: _styles.backToChannelsBottonIconSize),
              Text(locals.backToChannels)
            ],
          ),
        ),
      ),
    );
  }

  Widget _tools() {
    return Container(
      margin:
          EdgeInsets.symmetric(vertical: _styles.circleButtonsMarginVertical),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _addSlideButton(),
          _tagsButton(),
        ],
      ),
    );
  }

  Widget _addSlideButton() {
    circleButtonBoxDecoration = BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: _styles.circleButtonsBorderRadius,
      border: Border.all(
        width: _styles.circleButtonsBorderWidth,
        color: Theme.of(context)
            .disabledColor
            .withOpacity(AppThemes.OPACITY_MIDDLE),
      ),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context)
              .disabledColor
              .withOpacity(AppThemes.OPACITY_MIDDLE),
          blurRadius: _styles.circleButtonsBlurRadius,
          spreadRadius: _styles.circleButtonsSpreadRadius,
          offset: _styles.circleButtonsOffset,
        ),
      ],
    );
    return Row(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(right: _styles.circleButtonRightMargin),
          height: _styles.circleButtonsSize,
          width: _styles.circleButtonsSize,
          decoration: circleButtonBoxDecoration,
          child: TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: _styles.circleButtonsBorderRadius),
            ),
            child:
                Image.asset(AppImages.addGradient, width: _styles.fabIconWidth),
            onPressed: !isLocked
                ? () {
                    Navigator.of(context)
                        .push(AppRoutes.addSlide(playlistId: playlist!.id));
                  }
                : null,
          ),
        ),
        Text(
          locals.addSlide,
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                color: Theme.of(context).secondaryHeaderColor,
              ),
        ),
      ],
    );
  }

  Widget _tagsButton() {
    return Row(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(right: _styles.circleButtonRightMargin),
          height: _styles.circleButtonsSize,
          width: _styles.circleButtonsSize,
          decoration: circleButtonBoxDecoration,
          child: TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: _styles.circleButtonsBorderRadius),
            ),
            child: Icon(
              Icons.settings,
              color: Theme.of(context).disabledColor,
            ),
            onPressed: !isLocked
                ? () {
                    Dialogs().showMainDialog(
                      content: PlaylistTags(
                          playlist: playlist,
                          changedPlaylist: (Playlist? _playlist) {
                            if (mounted)
                              setState(() {
                                playlist = _playlist;
                              });
                          }),
                      expandedByHeight: false,
                    );
                  }
                : null,
          ),
        ),
        Text(
          locals.tags,
          style: Theme.of(context)
              .primaryTextTheme
              .titleLarge
              ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        ),
      ],
    );
  }

  Widget _name() {
    return Form(
      key: _formKey,
      child: Container(
        alignment: Alignment.center,
        margin: _styles.textFieldsMargin,
        child: TextFormField(
          controller: nameController,
          enabled: !isLocked,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: locals.name.toUpperCase(),
            alignLabelWithHint: true,
            labelStyle: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
          onChanged: (_) {
            _formKey.currentState!.validate();
          },
          validator: (_) => nameController.text.trim().isEmpty
              ? locals.channelNameCannotBeEmpty
              : null,
        ),
      ),
    );
  }

  Widget _description() {
    return Container(
      alignment: Alignment.center,
      margin: _styles.textFieldsMargin,
      child: TextFormField(
        enabled: !isLocked,
        controller: descriptionController,
        textInputAction: TextInputAction.done,
        onChanged: (_) => _formKey.currentState!.validate(),
        decoration: InputDecoration(
          labelText: locals.description.toUpperCase(),
          alignLabelWithHint: true,
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
      ),
    );
  }

  Timer? timer;

  void inputFieldsListener() {
    if (timer != null) {
      timer!.cancel();
    }

    timer = Timer(
      Duration(milliseconds: 1500),
      () {
        if ((_formKey.currentState?.validate() ?? false) &&
            (playlist!.playlistName != nameController.text ||
                playlist!.description != descriptionController.text) &&
            !isLocked) {
          AppModel()
              .playlist
              .updatePlaylist(
                  description: descriptionController.text,
                  playlistName: nameController.text,
                  playlistId: playlist!.id.toString(),
                  isLocked: isLocked)
              .then((_) {
            FocusScope.of(context).requestFocus(FocusNode());
          });

          timer!.cancel();
        }
      },
    );
  }

  @override
  void dispose() {
    nameController.removeListener(inputFieldsListener);
    descriptionController.removeListener(inputFieldsListener);
    nameController.dispose();
    descriptionController.dispose();
    favoritePlaylistStreamSubscription?.cancel();
    playlistStreamSubscription?.cancel();
    super.dispose();
  }

  void init() {
    Future.delayed(Duration(seconds: 1), () {
      AppModel().workspaces.getConnections();
      AppModel().slide.getSlideTypes();
      AppModel().playlist.getFavorites();
      AppModel().slide.getFavorites();
    });
    isLocked = playlist!.isLocked;

    // Initial values.
    playlist = widget.playlist;

    getPlaylist();
    // Initialize name field controller.
    nameController.text = playlist!.playlistName ?? '';
    nameController.addListener(inputFieldsListener);

    // Initialize description field controller.
    descriptionController.text = playlist!.description ?? '';
    descriptionController.addListener(inputFieldsListener);

    // Get slides.
    slides = playlist!.slides ?? [];

    slides.forEach((slide) {
      // Get index.
      int index = slides.indexOf(slide);

      slidesInitialOrdering.add({"id": slide.id, "positionNumber": index});

      slideKeys.add(GlobalKey());
    });

    favoritePlaylistStreamSubscription = AppModel()
        .playlist
        .favoritePlaylistIds
        .listen((List<int?>? _favorites) {
      if (mounted) {
        setState(() {
          playlistIsFavorite = (_favorites ?? []).contains(playlist!.id);
        });
      }
    });

    playlistStreamSubscription =
        AppModel().playlist.playlistsStream.listen((List<Playlist?>? _list) {
      if (mounted) {
        _list?.forEach((Playlist? _playlist) {
          if (_playlist!.id == widget.playlist!.id) {
            slideKeys = [];
            isLocked = _playlist.isLocked;

            _playlist.slides?.forEach((slide) {
              // Get index.
              int? index = _playlist.slides?.indexOf(slide);

              slidesInitialOrdering
                  .add({"id": slide.id, "positionNumber": index});

              slideKeys.add(GlobalKey());
            });
            setState(() {
              playlist = _playlist;
              slides = _playlist.slides ?? [];
            });
          }
        });
      }
    });
  }
}
