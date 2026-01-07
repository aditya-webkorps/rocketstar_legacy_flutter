import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/playlist.dart';
import 'package:boldcast_v3/model/playlist_template.dart';
import 'package:boldcast_v3/model/selected_droprdown.dart';
import 'package:boldcast_v3/ui/pages/playlists/add_playlist/add_playlist_styles.dart';

class AddPlaylist extends StatefulWidget {
  @override
  _AddPlaylistState createState() => _AddPlaylistState();
}

class _AddPlaylistState extends State<AddPlaylist> {
  // Dropdown items.
  List<DropdownMenuItem<SelectedDropdown>> dropdownMenu = [];

  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Dropdown's selected data.
  SelectedDropdown? selectedDropdown;

  // Tex editing controllers.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // Loading status.
  bool isLoading = false;

  // Form key.
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final AddPlaylistStyles _styles = AddPlaylistStyles();

  @override
  void initState() {
    super.initState();
    nameController.addListener(() {
      if (mounted) setState(() {});
    });
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        playlistWidget(),
        if (isLoading) Dialogs().showLoading(color: Colors.transparent)
      ],
    );
  }

  Widget playlistWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                _name(),
                _description(),
                _template(),
              ],
            ),
          ),
        ),
        _saveButton(),
      ],
    );
  }

  Widget _saveButton() {
    final bool formIsValid =
        _formKey.currentState != null && _formKey.currentState!.validate();
    return Container(
      width: MediaQuery.of(context).size.width * _styles.saveButtonWidthFactor,
      margin: EdgeInsets.only(bottom: _styles.saveButtonMarginTop),
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: _styles.saveButtonBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: formIsValid && !isLoading ? null : Theme.of(context).disabledColor,
        ),
        child: Container(
          padding: _styles.saveButtonverticalPadding,
          child: Text(
            locals.create,
            style: Theme.of(context)
                .primaryTextTheme
                .labelLarge
                ?.copyWith(fontWeight: AppThemes.FONTWEIGHT_REGULAR),
          ),
        ),
        onPressed: formIsValid && !isLoading ? _addPlaylist : null,
      ),
    );
  }

  Future _addPlaylist() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final Playlist? playlist = await AppModel().playlist.addPlaylist(
        name: nameController.text,
        description: descriptionController.text,
        template: selectedDropdown);

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    if (playlist != null) {
      Navigator.of(context).pop();
      Navigator.of(context).push(AppRoutes.editPlaylist(playlist: playlist));
    }
  }

  Widget _template() {
    return Container(
      alignment: Alignment.center,
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.startingTemplete,
            style: Theme.of(context)
                .primaryTextTheme
                .titleMedium
                ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          ),
          Container(
            child: DropdownButton(
              value: selectedDropdown ?? null,
              items: dropdownMenu,
              disabledHint: Container(),
              style: Theme.of(context)
                  .primaryTextTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
              underline: Container(
                height: _styles.dropdownUnderlineHeight,
                color: Theme.of(context).colorScheme.secondary,
              ),
              isExpanded: true,
              onChanged: (dynamic _data) {
                if (mounted)
                  setState(() {
                    selectedDropdown = _data;
                  });
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _name() {
    return Container(
      alignment: Alignment.center,
      margin: _styles.textFieldsMargin,
      child: TextFormField(
        controller: nameController,
        decoration: InputDecoration(
          labelText: locals.name.toUpperCase(),
          alignLabelWithHint: true,
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
        ),
        validator: (_) => nameController.text.trim().isEmpty
            ? locals.channelNameCannotBeEmpty
            : null,
      ),
    );
  }

  Widget _description() {
    return Container(
      alignment: Alignment.center,
      margin: _styles.textFieldsMargin,
      child: TextFormField(
        controller: descriptionController,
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

  Future<void> fetchData() async {
    List<Playlist?> _favorites = [];
    List<PlaylistTemplate?> _templates = [];

    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    await Future.wait([
      AppModel().templates.getTemplates(),
      AppModel().playlist.getFavorites()
    ]).then((data) {
      _templates = data.first as List<PlaylistTemplate?>;
      _favorites = data.last as List<Playlist?>;
    });
    if (mounted) {
      setState(() {
        isLoading = false;
        dropdownMenu = AppModel().ui.generateDropdownItems(
            templates: _templates, favorites: _favorites);
      });
    }
  }
}
