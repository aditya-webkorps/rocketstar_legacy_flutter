import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/pages/support/support_styles.dart';


// class DialogContent extends StatefulWidget {
//   final Function showLoadingFn;
//   DialogContent({required this.showLoadingFn});
//   @override
//   _DialogContentState createState() => _DialogContentState();
// }

// class _DialogContentState extends State<DialogContent> {
//   AppLocalizations? locals;
//   int? selectedReportType;
//   late bool isLoading;
//   TextEditingController? commentsTextEditingController;

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     locals = AppLocalizations.of(context);
//   }

//   @override
//   void initState() {
//     selectedReportType = 1;
//     commentsTextEditingController = TextEditingController();
//     isLoading = false;
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: <Widget>[
//         Container(
//           padding:
//               EdgeInsets.symmetric(horizontal: dialogContentPaddingHorizontal),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: <Widget>[
//               dialogHeader(),
//               supportTypeField(),
//               commentsField(),
//             ],
//           ),
//         ),
//         isLoading ? Dialogs().showLoading() : Container(),
//         saveButton()
//       ],
//     );
//   }

//   Widget saveButton() {
//     return Align(
//       alignment: Alignment.bottomCenter,
//       child: CupertinoButton(
//         child: Text(
//           AppLocalizations.of(context)!.save.toUpperCase(),
//           style: Theme.of(context)
//               .primaryTextTheme
//               .titleLarge
//               ?.copyWith(color: Theme.of(context).scaffoldBackgroundColor),
//         ),
//         color: Theme.of(context).primaryColor,
//         borderRadius: BorderRadius.circular(dialogButtonBorderRadius),
//         pressedOpacity: AppThemes.OPACITY_MIDDLE,
//         onPressed: () async {
//           if (commentsTextEditingController?.text != null &&
//               commentsTextEditingController!.text.isNotEmpty &&
//               selectedReportType != null &&
//               mounted) {
//             setState(() {
//               isLoading = true;
//             });
//             widget.showLoadingFn(true);
//             await AppModel().userResponse.addUserResponses(
//                 requestType: selectedReportType,
//                 comment: commentsTextEditingController!.text);
//             setState(() {
//               isLoading = false;
//             });
//             widget.showLoadingFn(false);
//           }
//         },
//       ),
//     );
//   }

//   Widget dialogHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: <Widget>[
//         Text(
//           locals!.requestSupport,
//           style: Theme.of(context).primaryTextTheme.headlineLarge
//         ),
//         Image.asset(AppImages.supportQuestion,
//             color: Theme.of(context).primaryColorDark,
//             width: MediaQuery.of(context).size.width * supportIconWidthFactor)
//       ],
//     );
//   }

//   Widget commentsField() {
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: fieldsMarginVertical),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: <Widget>[
//           Text(
//             locals!.comments.toUpperCase(),
//             style: Theme.of(context).primaryTextTheme.bodySmall,
//             textAlign: TextAlign.left,
//           ),
//           TextField(
//             controller: commentsTextEditingController,
//             decoration: InputDecoration(
//               enabledBorder: UnderlineInputBorder(
//                 borderSide: BorderSide(
//                   width: borderWidth,
//                   color: Theme.of(context).colorScheme.secondary,
//                 ),
//               ),
//               focusedBorder: UnderlineInputBorder(
//                 borderSide: BorderSide(
//                   color: Theme.of(context).primaryColorDark,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget supportTypeField() {
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: fieldsMarginVertical),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: <Widget>[
//           Text(
//             locals!.supportType.toUpperCase(),
//             style: Theme.of(context).primaryTextTheme.bodySmall,
//             textAlign: TextAlign.left,
//           ),
//           DropdownButton(
//             isExpanded: true,
//             value: selectedReportType,
//             underline: Container(
//               color: Theme.of(context).colorScheme.secondary,
//               height: borderWidth,
//             ),
//             onChanged: (dynamic _value) {
//               if (mounted) {
//                 setState(() {
//                   selectedReportType = _value;
//                 });
//               }
//             },
//             items: [
//               DropdownMenuItem(child: Text(locals!.reportBug), value: 1),
//               DropdownMenuItem(child: Text(locals!.reportHelp), value: 2),
//               DropdownMenuItem(child: Text(locals!.makeSuggestion), value: 3),
//             ],
//           )
//         ],
//       ),
//     );
//   }
// }
