import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/tags/playlist_tags_styles.dart';

class PlaylistTags extends StatefulWidget {
  final Playlist? playlist;
  final Function(Playlist?) changedPlaylist;

  PlaylistTags({required this.playlist, required this.changedPlaylist});

  @override
  _PlaylistTagsState createState() => _PlaylistTagsState(playlist: playlist);
}

class _PlaylistTagsState extends State<PlaylistTags> {
  _PlaylistTagsState({required this.playlist});

  // Playlist object.
  Playlist? playlist;

  // Tags list.
  List _tags = [];

  // Loacalization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Tag's controller.
  final TextEditingController _tagController = TextEditingController();

  // Tag's focus node.
  final FocusNode _tagFieldFocusNode = FocusNode();

  // Loading status.
  bool? isLoading = false;

  // Styles object.
  final PlaylistTagStyles _styles = PlaylistTagStyles();

  @override
  void initState() {
    widget.playlist?.tags?.forEach((tag) => _tags.add(tag));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          header(),
          tagsView(),
          update(),
        ],
      ),
    );
  }

  Widget tagsView() {
    return Column(
      children: <Widget>[
        Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height *
                  _styles.tagsSectionMaxHeight),
          margin: _styles.tagsSectionMarginVertical,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: _styles.tagsSpacing,
              runSpacing: _styles.tagsSpacing,
              alignment: WrapAlignment.start,
              children: _tags.map((_tag) {
                return Container(
                  padding: _styles.actionChipPadding,
                  decoration: BoxDecoration(
                      color: Theme.of(context).primaryColorDark,
                      borderRadius: _styles.actionBUttonBorderRadius),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          _tag.toString(),
                          maxLines: _styles.tagActionButtonMaxLine,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .primaryTextTheme
                              .titleMedium
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .scaffoldBackgroundColor),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            left: _styles.actionButtonRemoveIconPaddingLeft),
                        child: GestureDetector(
                          child: Icon(
                            Icons.highlight_off,
                            color: Theme.of(context).scaffoldBackgroundColor,
                          ),
                          onTap: () {
                            if (mounted) setState(() => _tags.remove(_tag));
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        _addTag(),
      ],
    );
  }

  Widget _addTag() {
    return TextFormField(
      controller: _tagController,
      focusNode: _tagFieldFocusNode,
      decoration: InputDecoration(
        labelText: locals.slideTags,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
        suffix: GestureDetector(
          child: Icon(Icons.add),
          onTap: () {
            if (_tagController.text.trim().isNotEmpty &&
                !_tags.contains(_tagController.text) &&
                mounted) {
              setState(() => _tags.add(_tagController.text));
            }

            _tagController.clear();
          },
        ),
      ),
    );
  }

  Widget header() => Text(
        '${locals.channel} ${locals.options}',
        style: Theme.of(context).primaryTextTheme.headlineLarge
      );

  Widget update() {
    return Container(
      margin:
          EdgeInsets.symmetric(vertical: _styles.updateButtonVerticalMargin),
      child: TextButton(
        onPressed: () async {
          AppModel()
              .playlist
              .addTags(tags: _tags, playlistId: widget.playlist!.id);
          playlist!.tags = _tags;
          widget.changedPlaylist(playlist);
          AppModel().playlist.getPlaylistsByWorkspaceId();
          Navigator.of(context).pop();
        },
        style: TextButton.styleFrom(
          padding: _styles.updateButtonPadding,
          shape: RoundedRectangleBorder(
              borderRadius: _styles.actionBUttonBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          locals.update.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
              fontWeight: AppThemes.FONTWEIGHT_REGULAR,
              color: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
    );
  }
}
