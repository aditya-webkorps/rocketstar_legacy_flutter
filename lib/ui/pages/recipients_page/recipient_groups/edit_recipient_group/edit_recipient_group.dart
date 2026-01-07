import 'dart:async';

// import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/edit_recipient_group/edit_recipient_group_styles.dart';
import 'package:boldcast_v3/ui/pages/recipients_page/recipient_groups/add_recipient_group/add_recipient_group_styles.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/recipient/recipient_group.dart';
import 'package:boldcast_v3/management/app_model.dart';

class EditRecipientGroup extends StatefulWidget {
  final RecipientGroup? group;
  final Function(bool) isLoading;
  EditRecipientGroup({required this.group, required this.isLoading});

  @override
  _EditRecipientGroupState createState() => _EditRecipientGroupState();
}

class _EditRecipientGroupState extends State<EditRecipientGroup> {
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;
  StreamSubscription? recipientGroupStreamSubscription;
  RecipientGroup? group;
  bool isLocked = false;
  // Tag's controller.
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();

  int? selectedPlaylistDropdown;
  List<DropdownMenuItem<int>>? playlistDropdownMenu = [];
  List<String>? _tags = [];

  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();
  final AddRecipientGroupStyles _styles = AddRecipientGroupStyles();

  @override
  void initState() {
    init();
    super.initState();
  }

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
            _update(),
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
            locals.editRecipienGroup,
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
      validator: (_) => _groupNameController.text.trim().isNotEmpty
          ? null
          : locals.groupNameCannotBeEmpty,
    );
  }

  Widget _update() {
    return Padding(
      padding: _styles.updateButtonPadding,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: _styles.mainBorderRadius),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        child: Text(
          AppLocalizations.of(context)!.update.toUpperCase(),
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
            await AppModel().recipientsGroups.updateRecipientGroup(
                  groupName: _groupNameController.text,
                  tags: _tags,
                  recipientGroupId: group!.id,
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
              children: _tags!.map((_tag) {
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
                            if (mounted) setState(() => _tags!.remove(_tag));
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
                !_tags!.contains(_tagController.text) &&
                mounted) setState(() => _tags!.add(_tagController.text));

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

      if (!playlistIdentifiers.contains(selectedPlaylistDropdown))
        selectedPlaylistDropdown = null;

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

  void init() {
    group = widget.group;
    isLocked = widget.group?.isLocked ?? false;
    selectedPlaylistDropdown = widget.group?.playlist?.id as int?;
    (widget.group?.tags ?? []).forEach((tag) => _tags!.add(tag));
    _groupNameController.text = group?.groupName ?? '';
    recipientGroupStreamSubscription =
        AppModel().recipientsGroups.recipientsGroupsStream.listen(
      (_recipients) {
        if (mounted && _recipients.containsKey(widget.group!.id)) {
          setState(() {
            group = _recipients[widget.group!.id];
            isLocked = group!.isLocked ?? false;
            selectedPlaylistDropdown = group?.playlist?.id as int?;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    recipientGroupStreamSubscription?.cancel();
    super.dispose();
  }
}
