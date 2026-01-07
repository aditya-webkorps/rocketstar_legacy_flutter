import 'dart:math';

import 'package:boldcast_v3/ui/pages/playlists/playlists_styles.dart';
import 'package:boldcast_v3/ui/pages/playlists/preview/preview_styles.dart';
import 'package:flutter/material.dart';

// import 'package:webview_flutter/webview_flutter.dart';

import 'package:boldcast_v3/api/headers.dart';
import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/dialogs.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';

class PreviewPage extends StatefulWidget {
  final String url;
  final String? title;
  PreviewPage({required this.url, required this.title});

  @override
  State<StatefulWidget> createState() {
    return _PreviewPageState();
  }
}

class _PreviewPageState extends State<PreviewPage> {
  late bool isLoading;

  @override
  void initState() {
    super.initState();
    isLoading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isLoading
          ? Theme.of(context).scaffoldBackgroundColor
          : AppThemes.previewBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size(
            MediaQuery.of(context).size.width, PlaylistStyles().appbarHeight),
        child: TopBar(
          title: widget.title,
          showBackButton: true,
        ),
      ),
      body: Stack(
        children: <Widget>[
          Transform.scale(
            scale: 1.5,
            child: Transform.rotate(
              angle: pi / 2,
              // child: WebView(
              //   javascriptMode: JavascriptMode.unrestricted,
              //   onWebViewCreated: (controller) {
              //     if (mounted) {
              //       setState(() {
              //         isLoading = true;
              //       });
              //     }

              //     controller.loadUrl(
              //       widget.url,
              //       headers: {
              //         'Authorization': ApiHeaders.authorization,
              //         'Content-type': ApiHeaders.contentType,
              //       },
              //     );
              //   },
              //   onPageFinished: (_) {
              //     if (mounted)
              //       setState(() {
              //         isLoading = false;
              //       });
              //   },
              // ),
            ),
          ),
          isLoading
              ? Dialogs().showLoading(color: Colors.transparent)
              : Container()
        ],
      ),
    );
  }
}
