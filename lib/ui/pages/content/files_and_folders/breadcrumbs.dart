import 'package:boldcast_v3/ui/pages/content/files_and_folders/breadcrumbs_styles.dart';
import 'package:flutter/material.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/model/asset_folder.dart';
import 'package:boldcast_v3/localization/localization.dart';

class BreadCrumbs extends StatefulWidget {
  final Function(AssetFolder?) onTap;
  BreadCrumbs({required this.onTap});

  @override
  _BreadCrumbsState createState() => _BreadCrumbsState();
}

class _BreadCrumbsState extends State<BreadCrumbs> {
  @override
  void didUpdateWidget(BreadCrumbs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mounted) setState(() {});
  }

  final BreadCrumbsStyles _styles = BreadCrumbsStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _styles.beadcrumbsSectionHeight,
      alignment: Alignment.center,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppModel().assets.foldersStack.length + 1,
        itemBuilder: (context, int index) {
          return InkWell(
            onTap: () {
              int _lastIndex = AppModel().assets.foldersStack.length - index;
              for (var i = 0; i < _lastIndex; i++) {
                AppModel().assets.changeRootFolder(null);
              }
              if (index == 0)
                widget.onTap(null);
              else
                widget.onTap(AppModel().assets.foldersStack[index - 1]);
              setState(() {});
            },
            child: Container(
              padding: _styles.foldernamePadding,
              alignment: Alignment.center,
              child: Text(
                index == 0
                    ? AppLocalizations.of(context)!.home
                    : AppModel().assets.foldersStack[index - 1]?.folderName ??
                        '',
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
        separatorBuilder: (context, int index) => Icon(
          Icons.arrow_forward_ios,
          size: _styles.arrowSize,
        ),
      ),
    );
  }
}
