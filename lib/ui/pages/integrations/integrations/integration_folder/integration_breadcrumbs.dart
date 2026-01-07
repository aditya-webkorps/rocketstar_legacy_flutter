import 'package:boldcast_v3/model/integration_folder.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/breadcrumbs_styles.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_inherited_widget.dart';
import 'package:flutter/material.dart';

class IntegrationBreadCrumbs extends StatefulWidget {
  @override
  _IntegrationBreadCrumbsState createState() => _IntegrationBreadCrumbsState();
}

class _IntegrationBreadCrumbsState extends State<IntegrationBreadCrumbs> {
  @override
  void didUpdateWidget(IntegrationBreadCrumbs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (mounted) setState(() {});
  }

  final BreadCrumbsStyles _styles = BreadCrumbsStyles();

  @override
  Widget build(BuildContext context) {
    final List<IntegrationFolder> _stack =
        IntegrationsFolders.of(context)!.foldersStack;
    return Container(
      height: _styles.beadcrumbsSectionHeight,
      alignment: Alignment.center,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _stack.length,
        itemBuilder: (context, int index) {
          return InkWell(
            onTap: () {
              int _lastIndex = _stack.length - index - 1;
              for (var i = 0; i < _lastIndex; i++) {
                IntegrationsFolders.of(context)!.removeCurrentPage();
              }
              IntegrationsFolders.of(context)!.getFolders(
                parameters: index != 0 ? {'folderId': _stack[index].id} : {},
              );
            },
            child: Container(
              padding: _styles.foldernamePadding,
              alignment: Alignment.center,
              child: Text(
                _stack[index].name ?? '',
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
