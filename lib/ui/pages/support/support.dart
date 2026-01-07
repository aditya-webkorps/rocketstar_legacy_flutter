import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/widgets/appbar/appbar.dart';
import 'package:boldcast_v3/ui/widgets/drawer.dart';

class SupportPage extends StatefulWidget {
  @override
  _SupportPageState createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  late bool isLoading = false;

  @override
  void dispose() {
    AppModel().ui.changePage(remove: true, currentPage: AppRoutes.support);
    super.dispose();
  }

  @override
  void initState() {
    AppModel().ui.changePage(newPage: AppRoutes.support);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DrawerMenu(),
      // endDrawer: EndDrawer(),
      appBar: PreferredSize(
        preferredSize: Size(MediaQuery.of(context).size.width, 55),
        child: TopBar(
          showBackButton: true,
        ),
      ),
      body: Stack(
        children: <Widget>[
          InAppWebView(
            initialOptions: InAppWebViewGroupOptions(
              crossPlatform: InAppWebViewOptions(javaScriptEnabled: true),
            ),
            // onPageFinished: (_) {
            //   if (mounted) setState(() => isLoading = false);
            // },

            onWebViewCreated: (InAppWebViewController controller) async {
              if (mounted) setState(() => isLoading = true);

              await controller.loadFile(
                  assetFilePath: 'assets/html/support_request.html');
            },
          ),
          if (isLoading) Dialogs().showLoading()
        ],
      ),
    );
  }
}

// class _SupportPageState extends State<SupportPage> {
//   AppLocalizations locals;
//   bool isLoading;
//   List<UserRequest> userRequests = [];

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     locals = AppLocalizations.of(context);
//   }

//   @override
//   void initState() {
//     super.initState();
//     isLoading = false;
//     getData();
//   }

//   Future getData() async {
//     if (mounted) {
//       setState(() {
//         isLoading = true;
//       });
//     }

//     userRequests = await AppModel().userResponse.getUserResponses();

//     if (mounted) {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   Future showLoadingFn(bool status) async {
//     if (status) {
//       Future.delayed(Duration.zero, () {
//         setState(() {
//           isLoading = true;
//         });
//       });
//     } else if (!status) {
//       Future.delayed(Duration.zero, () async {
//         Navigator.of(context).pop();
//         await getData();

//         setState(() {
//           isLoading = false;
//         });
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: <Widget>[
//         Scaffold(
//           drawer: DrawerMenu(),
//           endDrawer: EndDrawer(),
//           appBar: PreferredSize(
//             preferredSize: Size(MediaQuery.of(context).size.width, 55),
//             child: TopBar(title: locals.support),
//           ),
//           body: Container(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: <Widget>[
//                 header(),
//                 requests(),
//                 requestSupportButton(),
//               ],
//             ),
//           ),
//         ),
//         isLoading ? Dialogs().showLoading() : Container(),
//       ],
//     );
//   }

//   Widget requestSupportButton() {
//     return Container(
//       alignment: Alignment.center,
//       margin: EdgeInsets.only(bottom: dialogButtonMarginBottom),
//       child: CupertinoButton(
//         child: Text(
//           AppLocalizations.of(context).requestSupport.toUpperCase(),
//           style: Theme.of(context)
//               .primaryTextTheme
//               .title
//               ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
//         ),
//         onPressed: () {
//           Dialogs().showMainDialog(
//             content: DialogContent(showLoadingFn: showLoadingFn),
//           );
//         },
//         pressedOpacity: AppThemes.OPACITY_MIDDLE,
//         color: Theme.of(context).primaryColor,
//         borderRadius: BorderRadius.circular(dialogButtonBorderRadius),
//       ),
//     );
//   }

//   Widget header() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: contentPaddingHorizontal),
//       margin: EdgeInsets.symmetric(vertical: headerMarginVertical),
//       child: Text(
//         locals.supportRequestHistory,
//         style: Theme.of(context)
//             .primaryTextTheme
//             .headline
//             ?.copyWith(color: Theme.of(context).primaryColorLight),
//       ),
//     );
//   }

//   Widget requests() {
//     return Expanded(
//       child: ListView.builder(
//         itemCount: userRequests.length,
//         reverse: true,
//         itemBuilder: (BuildContext context, int index) {
//           return historyTile(userRequests[index]);
//         },
//       ),
//     );
//   }

//   Widget historyTile(UserRequest request) {
//     return Container(
//       padding: EdgeInsets.only(
//         left: contentPaddingHorizontal,
//         right: contentPaddingHorizontal,
//         bottom: historyTilePaddingVertical,
//       ),
//       margin: EdgeInsets.symmetric(vertical: historyItemMarginVertical),
//       decoration: BoxDecoration(
//         color: Theme.of(context).scaffoldBackgroundColor,
//         boxShadow: [
//           BoxShadow(
//             color: Theme.of(context)
//                 .colorScheme.secondary
//                 .withOpacity(AppThemes.OPACITY_MIDDLE),
//             blurRadius: boxShadowBlurRadius,
//             spreadRadius: boxShadowBlurSpreadRadius,
//             offset: Offset(0, 5),
//           )
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: <Widget>[
//           Container(
//             margin:
//                 EdgeInsets.symmetric(vertical: historyItemTitleMarginBottom),
//             child: Text(
//               request.type.typeName,
//               style: Theme.of(context).primaryTextTheme.headlineLargecopyWith(
//                   color: Theme.of(context).colorScheme.secondary,
//                   fontWeight: AppThemes.FONTWEIGHT_REGULAR),
//             ),
//           ),
//           Text(
//             request.summary,
//             style: Theme.of(context)
//                 .primaryTextTheme
//                 .title
//                 ?.copyWith(color: Theme.of(context).secondaryHeaderColor),
//           ),
//         ],
//       ),
//     );
//   }
// }
