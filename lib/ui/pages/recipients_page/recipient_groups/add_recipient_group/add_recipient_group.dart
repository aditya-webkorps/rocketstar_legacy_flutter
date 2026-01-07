import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/add_recipient_group/add_recipient_group_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';

class AddRecipientGroup extends StatefulWidget {
  final Function(bool) isLoading;

  AddRecipientGroup({required this.isLoading});

  @override
  _AddRecipientGroupState createState() => _AddRecipientGroupState();
}

class _AddRecipientGroupState extends State<AddRecipientGroup> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Tag's controller.
  final TextEditingController _tagController = TextEditingController();

  // Groupname controller.
  final TextEditingController _groupNameController = TextEditingController();

  // Selected playlist id.
  int? selectedPlaylistDropdown;

  // Playlist items.
  List<DropdownMenuItem<int>> playlistDropdownMenu = [];

  // Tags list.
  List<String> _tags = [];

  // Form key.
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final AddRecipientGroupStyles _styles = AddRecipientGroupStyles();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _header(),
            _groupName(),
            _playlistDropdown(),
            _tagsView(),
            _create(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: _styles.headerPaddingHorizontal,
      margin: _styles.headerMarginVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            locals.newRecipientGroup,
            style: Theme.of(context).primaryTextTheme.headlineLarge
          ),
          Icon(
            CustomIcons.recipient,
            size: _styles.tileIconWidth,
            color: Theme.of(context).primaryColorDark,
          )
        ],
      ),
    );
  }

  Widget _groupName() {
    return TextFormField(
      controller: _groupNameController,
      decoration: InputDecoration(
        labelText: locals.name,
        labelStyle: Theme.of(context)
            .primaryTextTheme
            .titleLarge
            ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
      ),
      validator: (_) => (_groupNameController.text.trim().isNotEmpty)
          ? null
          : locals.groupNameCannotBeEmpty,
    );
  }

  Widget _create() {
    return Padding(
      padding: _styles.updateButtonPadding,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: _styles.mainBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context)!.create.toUpperCase(),
          style: Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
        ),
        onPressed: () async {
          bool formIsValid = _formKey.currentState!.validate();
          if (formIsValid) {
            widget.isLoading(true);
            Navigator.of(context).pop();
            await AppModel().recipientsGroups.addRecipientGroup(
                  groupName: _groupNameController.text,
                  tags: _tags,
                  playlistId: selectedPlaylistDropdown,
                );
            widget.isLoading(false);
          }
        },
      ),
    );
  }

  Widget _tagsView() {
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
                  padding: _styles.actionChipPaddingHorizontal,
                  decoration: BoxDecoration(
                      color: Theme.of(context).primaryColorDark,
                      borderRadius: _styles.mainBorderRadius),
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
                        padding: _styles.actionButtonRemoveIconPaddingLeft,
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

  Widget _playlistDropdown() {
    Widget disabledWidget = Container();
    if ((AppModel().playlist.playlistsStream.value ?? [])
        .isNotEmpty) {
      List<int?> playlistIdentifiers = [];
      for (var item
          in AppModel().playlist.playlistsStream.value ?? []) {
        playlistIdentifiers.add(item!.id);
        if (selectedPlaylistDropdown == item.id) {
          disabledWidget = Text(
            item.playlistName!,
            style: Theme.of(context)
                .primaryTextTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).disabledColor),
          );
        }
      }

      if (!playlistIdentifiers.contains(selectedPlaylistDropdown)) {
        selectedPlaylistDropdown = null;
      }

      playlistDropdownMenu = AppModel().ui.generatePlaylistDropdownItems(
            playlist:
                AppModel().playlist.playlistsStream.value ?? [],
          );
    }

    return Container(
      margin: _styles.dropdownVerticalMargin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            locals.pinnedChannel,
            style: Theme.of(context)
                .primaryTextTheme
                .titleLarge
                ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
          ),
          DropdownButton(
              value: selectedPlaylistDropdown,
              items: playlistDropdownMenu,
              disabledHint: disabledWidget,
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
                selectedPlaylistDropdown = _data;
                FocusScope.of(context).requestFocus(FocusNode());
                if (mounted) setState(() {});
              }),
        ],
      ),
    );
  }
}
