import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';

class CanvaBrowser extends InAppBrowser {
  late BuildContext context;

  void setContext(BuildContext c) {
    this.context = c;
  }

  // @override
  // void onLoadStart(String url){
  // }

  @override
  Future<bool> onCreateWindow(dynamic? req) async {
    this.hide();

    showDialog(
        context: context,
        builder: (context) => SimpleDialog(
              contentPadding: const EdgeInsets.all(0.0),
              children: [
                Container(
                  padding: const EdgeInsets.all(0.0),
                  width: window.physicalSize.width,
                  height: window.physicalSize.height,
                  child: InAppWebView(
                    // Setting the windowId property is important here!
                    windowId: req?.windowId,
                    initialOptions: InAppWebViewGroupOptions(
                      crossPlatform: InAppWebViewOptions(
                          //debuggingEnabled: true,
                          userAgent:
                              "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/86.0.4240.80 Safari/537.36"),
                    ),
                    onCloseWindow: (InAppWebViewController controller) {
                      Navigator.of(context).pop();
                      this.show();
                    },
                  ),
                )
              ],
            ));

    return true;
  }

  @override
  void onConsoleMessage(ConsoleMessage message) {
    //print(message);
  }

  void addJavaScriptHandler(String handlerName, JavaScriptHandlerCallback c) {
    final controller = this.webViewController;
    if (controller != null) {
      controller.addJavaScriptHandler(handlerName: handlerName, callback: c);
    }
  }
}
