/*fonts*/
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

const fontRegular = 'Regular';
const fontMedium = 'Medium';
const fontSemibold = 'Semibold';
const fontBold = 'Bold';
/* font sizes*/
const textSizeSmall = 12.0;
const textSizeSMedium = 14.0;
const textSizeMedium = 16.0;
const textSizeLargeMedium = 18.0;
const textSizeNormal = 20.0;
const textSizeLarge = 24.0;
const textSizeXLarge = 34.0;

/* margin */

const spacing_control_half = 2.0;
const spacing_control = 4.0;
const spacing_standard = 8.0;
const spacing_middle = 10.0;
const spacing_standard_new = 16.0;
const spacing_large = 24.0;
const spacing_xlarge = 32.0;
const spacing_xxLarge = 40.0;

final int timeOut = 60;
const int perPage = 10;

final String appName = 'EcoRider Driver';
bool notificationStatus = true;
int notificationId = 1;
final String packageName = 'com.driver.eco_rider_driver';
const String languageCode = 'languageCode';
final String baseUrl =
    'https://developmentalphawizz.com/eco_rider/api/driver/Authentication/';
final String playUrl =
    "https://play.google.com/store/apps/details?id=$packageName";
String? curUserId;
String? curTikId = '';
String? fcmToken;
String? term = "";
String? privacy = '';
String? returned = "";
String? delivery = "";
String? company = "";
String address = "";
String homeAddress = "";
String contactEmail = "";
String contactNo = "";
double latitude = 0;
double longitude = 0;
double latitudeTemp = 0;
double longitudeTemp = 0;
String proImage = "";
int likeCount = 0;
String bookingId = "";
String bankName = "",
    accountNumber = "",
    code = "",
    cheque = "",
    insurance = "";
String name = "",
    emergencyName = "",
    email = "",
    emergencyEmail = "",
    mobile = "",
    emergencyMobile = "",
    image = "",
    drivingImage = "",
    model2 = "",
    number = "",
    refer = "",
    panCard = "",
    adharCard = "",
    vehicle = "";
dynamic brand = "";
bool doLock = false;
String rating = "0";
bool notification = true;
String gender1 = "", dob = "";
String profileStatus = "";
String isActive = '';
String reject = '';
String razorPayKey = "rzp_test_LCkZbZ1I6bhewi";
String razorPaySecret = "YIg6iOU6AJRFeJDc0APQznVb";
final String baseUrl1 =
    'https://developmentalphawizz.com/eco_rider/api/driver/';
final String imgUrl = 'https://developmentalphawizz.com/eco_rider/';

double getHeight(double height) {
  double tempHeight = 0.0;
  tempHeight = ((height * 100) / 812).h;
  return tempHeight;
}

double getWidth(double width) {
  double tempWidth = 0.0;
  tempWidth = ((width * 100) / 375).w;
  return tempWidth;
}

/// Safe content width that never exceeds the visible screen area.
double contentWidth(BuildContext context, {double horizontalPadding = 32}) {
  final maxWidth = MediaQuery.of(context).size.width - horizontalPadding;
  return maxWidth > 0 ? maxWidth : MediaQuery.of(context).size.width;
}

/// Clamps a design width to the available screen space.
double responsiveWidth(BuildContext context, double designWidth,
    {double horizontalPadding = 32}) {
  final scaled = getWidth(designWidth);
  final maxWidth = contentWidth(context, horizontalPadding: horizontalPadding);
  return scaled > maxWidth ? maxWidth : scaled;
}

EdgeInsets screenPadding(BuildContext context,
    {double horizontal = 16, double vertical = 0}) {
  return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
}

Widget boxWidth(double width) {
  return SizedBox(
    width: getWidth(width),
  );
}

Widget boxHeight(double height) {
  return SizedBox(
    height: getHeight(height),
  );
}

navigateScreen(BuildContext context, Widget widget) {
  Navigator.push(
    context,
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => widget,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    ),
  );
}

navigateBackScreen(BuildContext context, Widget widget) {
  Navigator.pushReplacement(
    context,
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => widget,
      transitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    ),
  );
}

back(BuildContext context) {
  Navigator.pop(context);
}
