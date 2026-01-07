import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'package:boldcast_v3/api/boldcast_urls.dart';
import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/model/asset_file.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/files_and_folders_styles.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/content/files_and_folders/selected_files_inherited_widget.dart';

class FileView extends StatefulWidget {
  final AssetFile file;
  final Function(AssetFile)? onFileSelected;
  final bool selectable;
  final bool moveable;
  final Key? key;

  FileView({
    required this.file,
    required this.onFileSelected,
    this.selectable = false,
    this.moveable = false,
    this.key,
  }) : super(key: key);

  @override
  _FileView createState() => _FileView(
        file: file,
        onFileSelected: onFileSelected,
        selectable: selectable,
        moveable: moveable,
      );
}

class _FileView extends State {
  final AssetFile file;
  final Function(AssetFile)? onFileSelected;
  final bool selectable;
  final bool moveable;
  bool isDownloading = false;

  _FileView({
    required this.file,
    required this.onFileSelected,
    this.selectable = false,
    this.moveable = false,
  });

  @override
  void didUpdateWidget(FileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    setState(() {});
  }

  final FilesAndFoldersStyles _styles = FilesAndFoldersStyles();

  @override
  Widget build(BuildContext context) {
    bool _enabled = !selectable;
    if (selectable && onFileSelected != null) _enabled = true;
    if (moveable) _enabled = false;

    return Opacity(
      opacity: _enabled ? _styles.fileOpacityMax : _styles.fileOpacityMin,
      child: ColorFiltered(
        colorFilter: _enabled
            ? ColorFilter.mode(
                Colors.transparent,
                BlendMode.multiply,
              )
            : ColorFilter.mode(
                Theme.of(context).scaffoldBackgroundColor,
                BlendMode.saturation,
              ),
        child: InkWell(
          highlightColor: Theme.of(context)
              .primaryColorLight
              .withOpacity(_styles.folderPressedOpacity),
          splashColor: Theme.of(context)
              .primaryColorLight
              .withOpacity(_styles.folderPressedOpacity),
          onTap: onFileSelected != null && selectable
              ? () {
                  if (onFileSelected != null) onFileSelected!(file);
                }
              : () {
                  if (!moveable) {
                    SelectedFiles.of(context)!.removeAllAndAddFile(file: file);
                    setState(() {});
                  }
                },
          onLongPress: () {
            showGeneralDialog(
                context: context,
                barrierDismissible: true,
                barrierLabel: context.toString(),
                transitionDuration: _styles.dialogAnimationDuration,
                pageBuilder: (
                  BuildContext context,
                  Animation<double> animation1,
                  Animation<double> animation2,
                ) {
                  return Dialog(
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width *
                            _styles.previewDialogMaxWidth,
                        minHeight: MediaQuery.of(context).size.width *
                            _styles.previewDialogMinHeight,
                        maxHeight: MediaQuery.of(context).size.height *
                            _styles.previewDialogMaxHeight,
                      ),
                      child: BackdropFilter(
                        filter: _styles.dialogImageFilter,
                        child: Center(
                          child: InAppWebView(
                            initialOptions: InAppWebViewGroupOptions(
                              crossPlatform: InAppWebViewOptions(
                                userAgent:
                                    "Mozilla/5.0 (iPad; CPU iPhone OS 13_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko)",
                                allowFileAccessFromFileURLs: true,
                                javaScriptEnabled: true,
                                allowUniversalAccessFromFileURLs: true,
                                javaScriptCanOpenWindowsAutomatically: true,
                                mediaPlaybackRequiresUserGesture: false,
                              ),
                              ios: IOSInAppWebViewOptions(
                                allowsLinkPreview: true,
                                allowsInlineMediaPlayback: true,
                                allowsAirPlayForMediaPlayback: true,
                                allowsPictureInPictureMediaPlayback: true,
                              ),
                            ),
                            initialUrlRequest: URLRequest(
                              url: WebUri(
                                  '${BoldcastUrls().assetsFilesUrl}${file.id}${BoldcastUrls().download}'),
                              headers: {
                                "Authorization": ApiHeaders.authorization
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                });
          },
          child: Padding(
            padding: _styles.fileAndFolderIconPadding,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: MediaQuery.of(context).size.width *
                      _styles.folderIconWidthFactor,
                  child: getImage(),
                ),
                Expanded(
                  child: Padding(
                    padding: _styles.fileAndFolderNamePadding,
                    child: Text(
                      file.assetName ?? '',
                      maxLines: _styles.assetNameMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .primaryTextTheme
                          .headlineSmall
                          ?.copyWith(
                            fontWeight: AppThemes.FONTWEIGHT_MEDIUM,
                            color: Theme.of(context).secondaryHeaderColor,
                          ),
                    ),
                  ),
                ),
                if (isDownloading)
                  Transform.scale(
                    scale: 0.5,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  )
                else if (!selectable && !moveable)
                  IconButton(
                    icon: Icon(Icons.download_outlined),
                    onPressed: !selectable && !moveable
                        ? () async {
                            if (mounted)
                              setState(() {
                                isDownloading = true;
                              });
                            await AppModel().assets.downloadAsset(file: file);
                            if (mounted)
                              setState(() {
                                isDownloading = false;
                              });
                          }
                        : null,
                  ),
                Checkbox(
                    activeColor: Theme.of(context).primaryColorDark,
                    value: SelectedFiles.of(context)!.contains(file: file),
                    onChanged: (bool? status) {
                      if (status == null || moveable) return;
                      if (status)
                        SelectedFiles.of(context)!.add(file: file);
                      else if (!status)
                        SelectedFiles.of(context)!.remove(file: file);

                      setState(() {});
                    }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Image getImage() {
    Image fileImage = Image.asset(AppImages.file);

    // Get file type.
    String fileType = file.assetExtension!.split('/').first;

    // Get file extension.
    String fileExtension = file.assetExtension!.split('/').last;

    if (fileType == 'image') {
      String fileUrl =
          '${BoldcastUrls().assetsFilesUrl}${file.id}${BoldcastUrls().download}';

      fileImage = Image.network(
        fileUrl,
        headers: {'Authorization': ApiHeaders.authorization},
        fit: BoxFit.cover,
        height:
            MediaQuery.of(context).size.width * _styles.folderIconWidthFactor,
      );
    } else {
      switch (fileExtension) {
        case 'vnd.openxmlformats-officedocument.presentationml.presentation':
          fileImage = Image.asset(
            AppImages.pptx,
            fit: BoxFit.cover,
          );
          break;
        case 'msword':
          fileImage = Image.asset(
            AppImages.docx,
            fit: BoxFit.cover,
          );
          break;
        case 'vnd.openxmlformats-officedocument.wordprocessingml.document':
          fileImage = Image.asset(
            AppImages.docx,
            fit: BoxFit.cover,
          );
          break;
        case 'mp4':
          fileImage = Image.asset(
            AppImages.mp4,
            fit: BoxFit.cover,
          );
          break;
        case 'pdf':
          fileImage = Image.asset(
            AppImages.pdf,
            fit: BoxFit.fitWidth,
          );
          break;
      }
    }
    return fileImage;
  }
}
