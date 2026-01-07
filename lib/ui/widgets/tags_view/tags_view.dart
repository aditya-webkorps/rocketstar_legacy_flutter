import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/ui/widgets/tags_view/tags_view_styles.dart';
import 'package:flutter/material.dart';

class TagsViewWidget extends StatefulWidget {
  final TextEditingController? tagsController;
  final List? tags;
  final String? label;
  final Function(List?) onChange;

  TagsViewWidget({
    required this.tagsController,
    required this.onChange,
    this.label,
    this.tags = const [],
  });

  @override
  _TagsViewWidgetState createState() => _TagsViewWidgetState(tags: tags);
}

class _TagsViewWidgetState extends State<TagsViewWidget> {
  List? tags;

  final TagsViewStyles _styles = TagsViewStyles();

  _TagsViewWidgetState({required this.tags});

  @override
  Widget build(BuildContext context) {
    return _tagsView();
  }

  Widget _tagsView() {
    return Column(
      children: <Widget>[
        Container(
          margin:
              EdgeInsets.symmetric(vertical: _styles.tagsSectionMarginVertical),
          child: Wrap(
            spacing: _styles.tagsSpacing,
            runSpacing: _styles.tagsSpacing,
            alignment: WrapAlignment.start,
            children: (tags ?? []).map((_tag) {
              return Container(
                padding: EdgeInsets.symmetric(
                    horizontal: _styles.actionChipPaddingHorizontal),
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
                              color: Theme.of(context).scaffoldBackgroundColor,
                            ),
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
                          tags!.remove(_tag);
                          widget.onChange(tags);
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        _addTag(),
      ],
    );
  }

  Widget _addTag() {
    return Container(
      child: TextFormField(
        controller: widget.tagsController,
        decoration: InputDecoration(
          labelText: widget.label ?? AppLocalizations().tags,
          labelStyle: Theme.of(context)
              .primaryTextTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.secondary),
          suffix: GestureDetector(
            child: Icon(Icons.add),
            onTap: () {
              if (widget.tagsController!.text.trim().isNotEmpty &&
                  !tags!.contains(widget.tagsController!.text) &&
                  mounted) {
                setState(() {
                  tags!.add(widget.tagsController!.text);
                  widget.onChange(tags);
                });
              }
              widget.tagsController!.clear();
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    tags = [];
    super.dispose();
  }
}
