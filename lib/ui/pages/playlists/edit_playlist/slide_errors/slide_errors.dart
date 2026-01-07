import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:boldcast_v3/base/themes.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/slide.dart';
import 'package:boldcast_v3/model/slide_error.dart';
import 'package:boldcast_v3/ui/pages/playlists/edit_playlist/slide_errors/slide_errors_styles.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class SlideErrors extends StatefulWidget {
  final Slide slide;
  final Function dispose;

  SlideErrors({
    required this.slide,
    required this.dispose,
  });

  @override
  State<StatefulWidget> createState() => _SlideErrorsState();
}

class _SlideErrorsState extends State<SlideErrors> {
  bool isLoading = false;
  final SlideErrorStyles _styles = SlideErrorStyles();

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          title(),
          header(),
          Expanded(
            child: ListView.separated(
              padding: _styles.scrollableSpacePaddingVertical,
              itemCount: widget.slide.errors?.length ?? 0,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(),
              itemBuilder: (BuildContext context, int index) =>
                  row(widget.slide.errors![index]),
            ),
          ),
        ],
      ),
      if (isLoading) Dialogs().showLoading(color: Colors.transparent)
    ]);
  }

  Widget title() {
    final ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);
    return Container(
      margin: _styles.titleMarginBottom,
      child: Text(
        AppLocalizations().castErrors.toUpperCase(),
        style:
            theme.primaryTextTheme.bodySmall?.copyWith(color: theme.primaryColor),
      ),
    );
  }

  Widget header() {
    final ThemeData theme =
        Theme.of(AppKeys.navigatorKey.currentState!.overlay!.context);

    final TextStyle _textStyle = theme.primaryTextTheme.bodyMedium?.copyWith(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD) ?? TextStyle(
        color: theme.secondaryHeaderColor,
        fontWeight: AppThemes.FONTWEIGHT_BOLD);

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            AppLocalizations().time,
            maxLines: 3,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
        Expanded(
          flex: _styles.messageSectionFlexFactor,
          child: Text(
            AppLocalizations().message,
            textAlign: TextAlign.start,
            style: _textStyle,
          ),
        ),
      ],
    );
  }

  Widget row(SlideError? error) {
    final DateTime _date = DateTime.fromMillisecondsSinceEpoch(
        error?.createdTimestamp?.toInt() ?? 0);

    final String _parsedDate = DateHelper.yMd.format(_date);

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            _parsedDate,
            maxLines: _styles.maxLine,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        Expanded(
          flex: _styles.messageSectionFlexFactor,
          child: Text(
            error?.message ?? '',
            maxLines: _styles.maxLine,
            style: Theme.of(context).primaryTextTheme.bodyMedium,
          ),
        ),
        IconButton(
          onPressed: () async {
            setState(() => isLoading = true);

            // Try delete slide.
            bool? deleted = await AppModel().slide.deleteSlideError(
                  slideId: widget.slide.id,
                  errorId: error?.id,
                );

            // If deleted successfully, remove local variable.
            if (deleted ?? false) widget.slide.errors?.remove(error);

            setState(() => isLoading = false);

            widget.dispose();
          },
          icon: Icon(
            Icons.delete_outline,
            color: Theme.of(context).secondaryHeaderColor,
          ),
        ),
      ],
    );
  }
}
