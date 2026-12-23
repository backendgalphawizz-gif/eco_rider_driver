import 'package:flutter/material.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';

class AppTheme {
  static const String fontFamily = 'Poppins';
  static Color primaryColor = Color(0xFFF25019);
  // static Color primaryColor = Color(0xff2942A7);
  static Color secondaryColor = Color(0xff000000);
  // static Color secondaryColor = Color(0xff029752);
  static Color hintColor = Colors.black;
  static Color ratingsColor = Color(0xff51971B);
  static Color starColor = Color(0xffB6E025);

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.white,
    primaryColor: primaryColor,
    hintColor: hintColor,
    primaryColorLight: Colors.white,
    dividerColor: hintColor,
    cardColor: Color(0xff202020),

    appBarTheme: AppBarTheme(
      backgroundColor: MyColorName.primaryLite,
      titleTextStyle: TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
          fontFamily: fontFamily,
          color: Colors.white),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.white,
      filled: true,
      floatingLabelStyle:
          TextStyle(fontWeight: FontWeight.w500, color: primaryColor),
      labelStyle: TextStyle(fontWeight: FontWeight.w500),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: AppTheme.primaryColor),
      ),
    ),
    cardTheme: const CardThemeData(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
    ),
    useMaterial3: false,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFF25019),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primaryColor,
      selectionColor: Color(0x33F25019),
      selectionHandleColor: primaryColor,
    ),
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: primaryColor,
    ),

    ///text theme
    textTheme: TextTheme(
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      labelLarge: TextStyle(fontSize: 18),
      bodyMedium: TextStyle(fontWeight: FontWeight.bold),
      bodySmall: TextStyle(color: Colors.black),
    ).apply(fontFamily: fontFamily),
  );

  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: Colors.white,
    primaryColor: primaryColor,
    hintColor: hintColor,
    primaryColorLight: Colors.black,
    dividerColor: hintColor,
    cardColor: Colors.white,
    cardTheme: const CardThemeData(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
    ),
    useMaterial3: false,

    ///appBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: MyColorName.primaryLite,
      titleTextStyle: TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
          fontFamily: fontFamily,
          color: Colors.white),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: Colors.white,
      filled: true,
      floatingLabelStyle:
          TextStyle(fontWeight: FontWeight.w500, color: primaryColor),
      labelStyle: TextStyle(fontWeight: FontWeight.w500),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: AppTheme.primaryColor),
      ),
    ),
    fontFamily: fontFamily,

    ///text theme
    textTheme: TextTheme(
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      labelLarge: TextStyle(fontSize: 18),
      // headline6: TextStyle(color: Colors.black),
      // headline5: TextStyle(color: Colors.black),
      // bodyText1: TextStyle(color: Colors.black),
      // subtitle1: TextStyle(color: Colors.black),
      // subtitle2: TextStyle(color: Colors.black),
      bodyMedium: TextStyle(fontWeight: FontWeight.bold),
      bodySmall: TextStyle(color: hintColor),
    ).apply(
      displayColor: Colors.black,
      bodyColor: Colors.black,
      decorationColor: Colors.black,
    ),
    // colorScheme: ColorScheme(background: Colors.white),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFF25019),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primaryColor,
      selectionColor: Color(0x33F25019),
      selectionHandleColor: primaryColor,
    ),
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: primaryColor,
    ),
  );
}

/// NAME         SIZE  WEIGHT  SPACING
/// headline1    96.0  light   -1.5
/// headline2    60.0  light   -0.5
/// headline3    48.0  regular  0.0
/// headline4    34.0  regular  0.25
/// headline5    24.0  regular  0.0
/// headline6    20.0  medium   0.15
/// subtitle1    16.0  regular  0.15
/// subtitle2    14.0  medium   0.1
/// body1        16.0  regular  0.5   (bodyText1)
/// body2        14.0  regular  0.25  (bodyText2)
/// button       14.0  medium   1.25
/// caption      12.0  regular  0.4
/// overline     10.0  regular  1.5
