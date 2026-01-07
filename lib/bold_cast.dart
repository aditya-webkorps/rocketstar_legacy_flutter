import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:boldcast_v3/localization/localization.dart';
import 'package:boldcast_v3/base/base.dart';

/// Root widget of the app.
///
/// Initializes the app, sets the title, loads localizations,
/// sets the app theme, defines the routes
class BoldCast extends StatelessWidget {
  final String initialRoute;
  BoldCast({required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RocketScreens CMS',

      // showPerformanceOverlay: true,
      navigatorKey: AppKeys.navigatorKey,

      // showPerformanceOverlay: true,
      // Uses theme provided in AppThemes class
      theme: AppThemes.appTheme,

      // Suppoted locales.
      supportedLocales: const [Locale('en')],

      // Localizations delegates.
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalWidgetsLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
      ],
      // App routes are specified in AppRoutes class
      initialRoute: initialRoute,

      // Set named routes list.
      routes: AppRoutes.routes,

      builder: (BuildContext context, Widget? widget) {
        TextTheme primaryTextTheme = Theme.of(context).primaryTextTheme;
        Size size = MediaQuery.of(context).size;

        double width = size.width;

        if (size.width > size.height) width = size.height;

        return Theme(
          data: Theme.of(context).copyWith(
            primaryTextTheme: primaryTextTheme?.copyWith(
              // headline: primaryTextTheme.headlineLarge?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.headlineLarge?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              displayLarge: primaryTextTheme.displayLarge?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.displayLarge?.fontSize ?? 57,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.displayLarge,
              displayMedium: primaryTextTheme.displayMedium?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.displayMedium?.fontSize ?? 45,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.displayMedium,
              displaySmall: primaryTextTheme.displaySmall?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.displaySmall?.fontSize ?? 36,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.displaySmall,
              headlineLarge: primaryTextTheme.headlineLarge?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.headlineLarge?.fontSize ?? 32,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.headlineLarge,
              headlineMedium: primaryTextTheme.headlineMedium?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.headlineMedium?.fontSize ?? 28,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.headlineMedium,
              headlineSmall: primaryTextTheme.headlineSmall?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.headlineSmall?.fontSize ?? 24,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.headlineSmall,
              bodyLarge: primaryTextTheme.bodyLarge?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.bodyLarge?.fontSize ?? 16,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.bodyLarge,
              bodyMedium: primaryTextTheme.bodyMedium?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.bodyMedium?.fontSize ?? 14,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.bodyMedium,
              labelLarge: primaryTextTheme.labelLarge?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.labelLarge?.fontSize ?? 14,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.labelLarge,
              // title: primaryTextTheme.titleLarge?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.titleLarge?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              // subtitle: primaryTextTheme.subtitle!?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.subtitle!?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              titleMedium: primaryTextTheme.titleMedium?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.titleMedium?.fontSize ?? 16,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.titleMedium,
              titleSmall: primaryTextTheme.titleSmall?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.titleSmall?.fontSize ?? 14,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.titleSmall,
              bodySmall: primaryTextTheme.bodySmall?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.bodySmall?.fontSize ?? 12,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.bodySmall,
              labelSmall: primaryTextTheme.labelSmall?.copyWith(
                fontSize: DynamicSize.font(
                  screenWidth: width,
                  size: primaryTextTheme.labelSmall?.fontSize ?? 11,
                  aspectRatio: size.aspectRatio,
                ),
              ) ?? primaryTextTheme.labelSmall,
              // display1: primaryTextTheme.display1!?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.display1!?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              // display2: primaryTextTheme.display2!?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.display2!?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              // display3: primaryTextTheme.display3!?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.display3!?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              // body1: primaryTextTheme.body1!?.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.body1!?.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
              // body2: primaryTextTheme.bodyMedium.copyWith(
              //   fontSize: DynamicSize.font(
              //     screenWidth: width,
              //     size: primaryTextTheme.bodyMedium.fontSize,
              //     aspectRatio: size.aspectRatio,
              //   ),
              // ),
            ),
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 1),
            child: widget!,
          ),
        );
      },
    );
  }
}
