import 'package:boldcast_v3/base/custom_icons.dart';
import 'package:boldcast_v3/model/integration_folder.dart' as model;
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_inherited_widget.dart';
import 'package:boldcast_v3/ui/pages/integrations/integrations/integration_folder/integration_folders_styles.dart';

import 'package:flutter/material.dart';

class IntegrationFolder extends StatelessWidget {
  final model.IntegrationFolder folder;
  final bool selected;
  final IntegrationFoldersStyles _styles = IntegrationFoldersStyles();

  IntegrationFolder({
    Key? key,
    required this.folder,
    required this.selected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        CustomIcons.folder,
        color: Theme.of(context).secondaryHeaderColor,
      ),
      onTap: () => IntegrationsFolders.of(context)!.setSelectedFolder(folder),
      onLongPress: () => IntegrationsFolders.of(context)!
          .getFolders(parameters: {'folderId': folder.id}),
      tileColor:
          IntegrationsFolders.of(context)!.selectedFolder?.id == folder.id
              ? Theme.of(context)
                  .primaryColorDark
                  .withOpacity(_styles.selectedTileBackgroundOpacity)
              : Colors.transparent,
      trailing: IconButton(
        color: Theme.of(context).secondaryHeaderColor,
        icon: Icon(Icons.arrow_forward),
        onPressed: () => IntegrationsFolders.of(context)!
            .getFolders(parameters: {'folderId': folder.id}),
      ),
      title: Text(
        folder.name ?? '',
        style: Theme.of(context).primaryTextTheme.bodyLarge?.copyWith(
              color: Theme.of(context).secondaryHeaderColor,
            ),
      ),
    );
  }
}
