import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/model/slide_type_full.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_breadcrumbs.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folder.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_inherited_widget.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_styles.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/end_drawer.dart';
import 'package:flutter/material.dart';

class IntegrationFolders extends StatefulWidget {
  final SlideTypeFull slide;
  final Map field;
  final String url;

  const IntegrationFolders({
    Key? key,
    required this.slide,
    required this.field,
    required this.url,
  }) : super(key: key);

  @override
  _IntegrationFoldersState createState() => _IntegrationFoldersState();
}

class _IntegrationFoldersState extends State<IntegrationFolders> {
  // Localization object.
  final AppLocalizations locals = AppLocalizations.of(GlobalContext.context)!;

  // Style object.
  final IntegrationFoldersStyles _styles = IntegrationFoldersStyles();

  // Inherited widget's object.
  late IntegrationsFolders _foldersInheritedWidget;

  @override
  void initState() {
    super.initState();
    getFolders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(
        title: '${locals.select} ${locals.folder}',
        showBackButton: true,
      ),
      endDrawer: EndDrawer(),
      body: StreamBuilder<Object>(
          stream: IntegrationsFolders.needUpdate,
          builder: (context, snapshot) {
            final _folders = _foldersInheritedWidget.folders;
            return Stack(
              children: [
                Column(
                  children: [
                    IntegrationBreadCrumbs(),
                    Expanded(
                      child: _folders.isNotEmpty
                          ? ListView.builder(
                              itemCount: _folders.length,
                              itemBuilder: (_, index) => IntegrationFolder(
                                folder: _folders[index],
                                selected: index == 2,
                                key: ValueKey(
                                    '${_folders[index].id}${_folders[index].name}$index'),
                              ),
                            )
                          : Center(
                              child: Text(
                                  AppLocalizations.of(context)!.noFoldersFound),
                            ),
                    )
                  ],
                ),
                Padding(
                  padding: _styles.selectButtonsPadding,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        FloatingActionButton(
                          child: Icon(Icons.check,
                              color: Theme.of(context).scaffoldBackgroundColor),
                          heroTag: locals.save,
                          backgroundColor:
                              _foldersInheritedWidget.selectedFolder == null
                                  ? Theme.of(context).colorScheme.secondary
                                  : Theme.of(context).primaryColor,
                          onPressed: _foldersInheritedWidget.selectedFolder !=
                                  null
                              ? () => Navigator.of(context)
                                  .pop(_foldersInheritedWidget.selectedFolder)
                              : null,
                        ),
                        FloatingActionButton(
                          child: Icon(Icons.cancel_outlined,
                              color: Theme.of(context).primaryColor),
                          backgroundColor:
                              Theme.of(context).scaffoldBackgroundColor,
                          heroTag: locals.cancel,
                          onPressed: Navigator.of(context).pop,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_foldersInheritedWidget.isLoading) Dialogs().showLoading()
              ],
            );
          }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _foldersInheritedWidget = IntegrationsFolders.of(context)!;
  }

  Future<void> getFolders() async =>
      WidgetsBinding.instance!.addPostFrameCallback((timeStamp) {
        _foldersInheritedWidget.setMainUrl(url: widget.url);
        _foldersInheritedWidget.getFolders();
      });
}
