import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pristine_andaman_driver/DrawerPages/Rides/ride_info_page.dart';
import 'package:pristine_andaman_driver/DrawerPages/notification_list.dart';
import 'package:pristine_andaman_driver/Locale/strings_enum.dart';
import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
import 'package:pristine_andaman_driver/Theme/colors.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/PushNotificationService.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/location_details.dart';
import 'package:pristine_andaman_driver/utils/map.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:pristine_andaman_driver/utils/widget.dart';
import 'package:sizer/sizer.dart';

import '../../Model/sos_model.dart';
import '../address.dart';
import '../app_drawer.dart';

class MenuTile {
  String title;
  String subtitle;
  IconData iconData;
  Function onTap;
  MenuTile(this.title, this.subtitle, this.iconData, this.onTap);
}

class OfflinePage extends StatefulWidget {
  String bookingId;
  OfflinePage(this.bookingId);

  @override
  _OfflinePageState createState() => _OfflinePageState();
}

class _OfflinePageState extends State<OfflinePage> with WidgetsBindingObserver {
  bool isOnline = false;
  GlobalKey<ScaffoldState> _drawerKey = GlobalKey();
  bool isAccountOpen = false;
  List<String> dataList = ["Online", "Offline"];
  //, "Home"
  int current = 1;
  var currentBookingStatus;
  bool condition = false;

  @override
  void initState() {
    print('booking id--->${widget.bookingId}');
    /* Future.delayed(Duration(seconds: 5), () {
      Navigator.pushNamed(context, PageRoutes.rideBookedPage);
    });*/
    // TODO: implement initState
    getLocation();
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    PushNotificationService notificationService = new PushNotificationService(
        context: context,
        onResult: (result) {
          print("boook" + result.toString());
          if (result.toString() == 'cancelled') {
            model = null;
            setState(() {});
          }

          if (result != null) {
            if (result == "yes") {
              registerToken();
            } else {
              if (!result.toString().contains("null") &&
                  isNumeric(result.toString())) {
                getBookingInfo(result);
              } else {
                getBookInfo();
              }
            }
          } else {
            getBookInfo();
          }
        });
    notificationService.initialise();

    // getBookingInfo("182");
    getProfile();
    getStatus();
    getCurrentInfo();
    if (widget.bookingId != "") {
      getBookingInfo(widget.bookingId);
    }
  }

  bool background = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (background) {
          background = false;
          onRefresh();
        }

        print("app in resumed from background"); //you can add your codes here
        break;
      case AppLifecycleState.inactive:
        background = true;
        print("app is in inactive state");
        break;
      case AppLifecycleState.paused:
        background = true;
        print("app is in paused state");
        break;
      case AppLifecycleState.detached:
        background = true;
        print("app has been removed");
        break;
      case AppLifecycleState.hidden:
        background = true;
        print("app has been hidden");
        // TODO: Handle this case.
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future onRefresh() async {
    await getCurrentInfo();
  }

  double minimumBal = 0;
  getSetting() async {
    try {
      setState(() {
        saveStatus = false;
      });
      Map params = {
        "user_id": curUserId.toString(),
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Authentication/minimum_balance"), params);
      setState(() {
        saveStatus = true;
      });
      if (response['status']) {
        var data = response["data"][0];
        print(data);
        minimumBal =
            double.tryParse(data['wallet_amount']?.toString() ?? '') ?? 0.0;
      } else {
        // UI.setSnackBar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      UI.setSnackBar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  String count = "0";
  getCount() async {
    try {
      setState(() {
        saveStatus = false;
      });
      Map params = {
        "driver_id": curUserId.toString(),
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "payment/count_noti_driver"), params);

      if (response['status']) {
        setState(() {
          count = response["noti_count"].toString();
        });
      } else {
        // UI.setSnackBar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      UI.setSnackBar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  MyRideModel? model;
  bool isNumeric(String s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }

  getBookingInfo(tempRefer) async {
    try {
      if (bookModel != null && getDifference()) {
        UI.setSnackBar("you have a booking in an hour", context);
        return;
      }
      setState(() {
        saveStatus = false;
        bookModel = null;
      });
      if (!isNumeric(tempRefer.toString())) {
        return;
      }
      Map params = {
        "booking_id": tempRefer.toString(),
        "driver_id": curUserId.toString(),
      };
      print("GET BOOKING ====== $params");
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "payment/get_booking_by_id"), params);
      setState(() {
        saveStatus = true;
        currentBookingStatus = response['status'];
      });
      print("BOOKING STATUS === $currentBookingStatus");
      if (response['status']) {
        var v = response["data"];
        if (mounted && bookModel == null)
          setState(() {
            model = MyRideModel.fromJson(v);
          });
        if (widget.bookingId != '') {
          bookingStatus(model!.id.toString(), "1");
        }
        /* showConfirm(RidesModel(v['id'], v['user_id'], v['username'], v['uneaque_id'], v['purpose'], v['pickup_area'],
            v['pickup_date'], v['drop_area'], v['pickup_time'], v['area'], v['landmark'], v['pickup_address'], v['drop_address'],
            v['taxi_type'], v['departure_time'], v['departure_date'], v['return_date'], v['flight_number'], v['package'],
            v['promo_code'], v['distance'], v['amount'], v['paid_amount'], v['address'], v['transfer'], v['item_status'],
            v['transaction'], v['payment_media'], v['km'], v['timetype'], v['assigned_for'], v['is_paid_advance'], v['status'], v['latitude'], v['longitude'], v['date_added'],
            v['drop_latitude'], v['drop_longitude'], v['booking_type'], v['accept_reject'], v['created_date']));*/
        //print(data);
      } else {
        setState(() {
          condition = true;
        });
        UI.setSnackBar(response['message'].toString(), context);
        // getBookingInfo(widget.bookingId);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  getBookInfo() async {
    try {
      setState(() {
        saveStatus = false;
      });
      //return;
      Map params = {
        "user_id": curUserId,
      };
      print('bjdbgbvhjbvg:_____${params}______');
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "payment/get_booking_details"), params);
      setState(() {
        saveStatus = true;
      });
      if (response['status'] && response["data"].length > 0) {
        var v = response["data"][0];
        setState(() {
          bookModel = MyRideModel.fromJson(v);
        });
        //print(data);
      } else {
        // setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar(getTranslated(context, "WRONG")!, context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  MyRideModel? bookModel;
  MyRideModel? model1;

  // Flag to avoid pushing RideInfoPage multiple times simultaneously
  bool _isNavigatingToRideInfo = false;

  getCurrentInfo() async {
    print("getCurrentInfo called");
    // Agar already RideInfoPage open hai to dobara push mat karo
    if (_isNavigatingToRideInfo) {
      print("Already navigating to RideInfoPage, skipping...");
      return;
    }
    try {
      setState(() {
        saveStatus = false;
        // bookModel ko null mat karo â€” ride card bina flicker ke dikhti rahe
      });
      Map params = {
        "driver_id": curUserId,
      };
      print("GET DRIVER BOOKING RIDE =======???? $params ");
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Payment/get_driver_booking_ride"), params);
      print(response);
      if (!mounted) return;
      setState(() {
        saveStatus = true;
      });
      if (response['status'] == true &&
          response["data"] != null &&
          (response["data"] as List).isNotEmpty) {
        var v = response["data"][0];
        if (!mounted) return;
        setState(() {
          model1 = MyRideModel.fromJson(v);
        });
        print('Active ride found, navigating to RideInfoPage...');
        _isNavigatingToRideInfo = true;
        var result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RideInfoPage(model1!)),
        );
        _isNavigatingToRideInfo = false;
        if (!mounted) return;
        // Ride complete / back aane par model1 clear karo or refresh karo
        setState(() {
          model1 = null;
        });
        getTodayInfo();
        // Dobara check karo â€” agar ride abhi bhi active hai to wapas RideInfoPage open hoga
        // (e.g. user ne back press kiya without completing)
        getCurrentInfo();
      } else {
        // Koi active ride nahi â€” normal home screen dikhao
        if (!mounted) return;
        setState(() {
          model1 = null;
        });
        getSetting();
        getCount();
        getTodayInfo();
        getBookInfo();
      }
    } on TimeoutException catch (_) {
      _isNavigatingToRideInfo = false;
      if (!mounted) return;
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    } catch (e) {
      _isNavigatingToRideInfo = false;
      print("getCurrentInfo error: $e");
      if (!mounted) return;
      setState(() {
        saveStatus = true;
      });
    }
  }

  String totalRide = "";
  String totalAmount = "";

  getTodayInfo() async {
    try {
      setState(() {
        saveStatus = false;
      });
      Map params = {
        "driver_id": curUserId,
        "type": "today",
      };
      print("TODAY RIDE PARAM ==== $params");
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Payment/get_todayride"), params);

      setState(() {
        saveStatus = true;
      });
      if (response['status']) {
        var v = response["data"];
        setState(() {
          totalAmount = response["total_amount"];
          totalRide = response["total_ride"];
        });
        /* showConfirm(RidesModel(v['id'], v['user_id'], v['username'], v['uneaque_id'], v['purpose'], v['pickup_area'],
            v['pickup_date'], v['drop_area'], v['pickup_time'], v['area'], v['landmark'], v['pickup_address'], v['drop_address'],
            v['taxi_type'], v['departure_time'], v['departure_date'], v['return_date'], v['flight_number'], v['package'],
            v['promo_code'], v['distance'], v['amount'], v['paid_amount'], v['address'], v['transfer'], v['item_status'],
            v['transaction'], v['payment_media'], v['km'], v['timetype'], v['assigned_for'], v['is_paid_advance'], v['status'], v['latitude'], v['longitude'], v['date_added'],
            v['drop_latitude'], v['drop_longitude'], v['booking_type'], v['accept_reject'], v['created_date']));*/

        //print(data);
      } else {
        //  setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  showConfirm(MyRideModel model) {
    showDialog(
        context: context,
        builder: (BuildContext context1) {
          return Dialog(
            child: Container(
              padding: EdgeInsets.all(getWidth(15)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  text("Ride Info",
                      fontSize: 10.sp,
                      fontFamily: fontMedium,
                      textColor: Colors.black),
                  Divider(),
                  boxHeight(10),
                  _rideAreaRow(Colors.green, model.pickupArea, model.pickupAddress),
                  boxHeight(10),
                  _rideAreaRow(Colors.red, model.dropArea, model.dropAddress),
                  boxHeight(10),
                  Divider(),
                  boxHeight(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      text("Payment Mode : ",
                          fontSize: 10.sp,
                          fontFamily: fontMedium,
                          textColor: Colors.black),
                      text(model.transaction!,
                          fontSize: 10.sp,
                          fontFamily: fontMedium,
                          textColor: Colors.black),
                    ],
                  ),
                  boxHeight(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      text("Ride Type : ",
                          fontSize: 10.sp,
                          fontFamily: fontMedium,
                          textColor: Colors.black),
                      text(model.bookingType!,
                          fontSize: 10.sp,
                          fontFamily: fontMedium,
                          textColor: Colors.black),
                    ],
                  ),
                  boxHeight(10),
                  model.sharing_type != null && model.sharing_type != ""
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            text("Sharing Type : ",
                                fontSize: 10.sp,
                                fontFamily: fontMedium,
                                textColor: Colors.black),
                            text(model.sharing_type!,
                                fontSize: 10.sp,
                                fontFamily: fontMedium,
                                textColor: Colors.black),
                          ],
                        )
                      : SizedBox(),
                  boxHeight(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      text("Booking On : ",
                          fontSize: 10.sp,
                          fontFamily: fontMedium,
                          textColor: Colors.black),
                      Expanded(
                          child: text(getDate(model.createdDate),
                              fontSize: 10.sp,
                              fontFamily: fontMedium,
                              textColor: Colors.black)),
                    ],
                  ),
                  boxHeight(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context1);
                          // Navigator.push(context, MaterialPageRoute(builder: (context)=>FindingRidePage()));
                        },
                        child: Container(
                          width: 30.w,
                          height: 5.h,
                          decoration:
                              boxDecoration(radius: 5, bgColor: Colors.grey),
                          child: Center(
                              child: text("Cancel",
                                  fontFamily: fontMedium,
                                  fontSize: 10.sp,
                                  isCentered: true,
                                  textColor: Colors.white)),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context1);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => RideInfoPage(model)));
                        },
                        child: Container(
                          width: 30.w,
                          height: 5.h,
                          decoration: boxDecoration(
                              radius: 5,
                              bgColor: Theme.of(context).primaryColor),
                          child: Center(
                              child: text("View",
                                  fontFamily: fontMedium,
                                  fontSize: 10.sp,
                                  isCentered: true,
                                  textColor: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
  }

  getLocation() {
    GetLocation location = new GetLocation(context, (result) {
      if (mounted) {
        setState(() {
          address = result.first.streetAddress;
          latitude = latitudeTemp;
          longitude = longitudeTemp;
        });
        // updateLocation();
      }
    }, status: true);
    location.getLoc();
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  updateLocation() async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "user_id": curUserId,
          "lat": latitude.toString(),
          "lang": longitude.toString()
        };
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "update_lat_lang_driver"), data);
        print(response);
        print(response);
        bool status = true;
        String msg = response['message'];

        // setSnackbar(msg, context);
        if (response['status']) {
        } else {}
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  getStatus() async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "user_id": curUserId,
        };
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "get_online_offline"), data);
        print(response);
        print(response);
        bool status = true;
        String msg = response['message'];

        // setSnackbar(msg, context);
        if (response['status']) {
          if (response['data'] == "1") {
            if (mounted)
              setState(() {
                current = 0;
              });
          } else if (response['data'] == "3") {
            if (mounted)
              setState(() {
                current = 2;
              });
          } else {
            if (mounted)
              setState(() {
                current = 1;
              });
          }
        } else {}
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  updateStatus(String status1) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "user_id": curUserId,
          "online_ofline": status1.toString(),
        };
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "update_driver_online"), data);
        print(response);
        print(response);
        bool status = true;
        String msg = response['message'];
        //  setSnackbar(msg, context);
        if (response['status']) {
        } else {}
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  bool acceptStatus = false;
  bookingStatus(String bookingId, status1) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "driver_id": curUserId,
          "accept_reject": status1.toString(),
          "booking_id": bookingId,
        };
        print("ACCEPT REJECT DRIVER ==== $data");
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "Payment/accept_reject_driver"), data);
        print(response);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        bool status = true;
        String msg = response['message'];
        setSnackbar(msg, context);
        if (response['status']) {
          setState(() {
            model = null;
          });
          if (status1 == "1") {
            getCurrentInfo();
          }
        } else {
          setState(() {
            model = null;
          });
        }
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  bool loading = true;
  bool saveStatus = true;
  String walletAccount = "";
  getProfile() async {
    try {
      setState(() {
        saveStatus = false;
      });
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      Map params = {
        "user_id": curUserId.toString(),
        "device_id": androidInfo.id.toString(),
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl + "get_profile_driver"), params);
      setState(() {
        saveStatus = true;
      });
      if (response['status']) {
        var data = response["data"];
        print(data);
        name = data['user_name'];
        mobile = data['phone'];
        email = data['email'];
        gender1 = data['gender'] ?? '';
        homeAddress = data['home_address'].toString();
        walletAccount = data['wallet_amount'];
        dob = data['dob'] ?? '';
        if (response['rating'] != null) {
          rating =
              (double.tryParse(response['rating']?.toString() ?? '') ?? 0.0)
                  .toStringAsFixed(2);
        }
        image =
            response['image_path'].toString() + data['user_image'].toString();
        drivingImage = response['image_path'].toString() +
            data['driving_licence_photo'].toString();
        print(image);
        imagePath = response['image_path'].toString();
        panCard = imagePath + data['pan_card'].toString();
        adharCard = imagePath + data['aadhar_card'].toString();
        vehicle = imagePath + data['vehical_imege'].toString();
        insurance = imagePath + data['insurance'].toString();
        cheque = imagePath + data['bank_chaque'].toString();
        brand = data['car_type'].toString();
        model2 = data['car_model'].toString();
        number = data['car_no'].toString();
        bankName = data['bank_name'].toString();
        accountNumber = data['account_number'].toString();
        code = data['ifsc_code'].toString();
        profileStatus = data['profile_status'].toString();
        isActive = data['is_active'].toString();
        reject = data['reject'].toString();
        print("dta" + data['profile_status'].toString());
        refer = data['referral_code'] ?? '';

        // Admin ne driver ko deactivate kar diya ho to login page par bhejo
        if (isActive == "0") {
          App.localStorage.clear();
          Common.logoutApi();
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => AlertDialog(
                title: const Text("Account Deactivated"),
                content: const Text(
                    "Your account has been deactivated by the admin. Please contact support."),
                actions: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: MyColorName.primaryLite),
                    child:
                        const Text("OK", style: TextStyle(color: Colors.white)),
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                          context, "Login", (route) => false);
                    },
                  ),
                ],
              ),
            );
          }
          return;
        }
      } else {
        setSnackbar(response['message'], context);
        App.localStorage.clear();
        Common.logoutApi();
        Navigator.pushNamedAndRemoveUntil(context, "Login", (route) => false);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  DateTime? currentBackPressTime;
  Future<bool> onWill() async {
    DateTime now = DateTime.now();
    print("okay");
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      print("no");
      Common().toast("Press back again to exit");
      return Future.value(false);
    }
    exit(1);
    return Future.value();
  }

  final colorizeColors = [
    Colors.purple,
    Colors.blue,
    Colors.yellow,
    Colors.red,
  ];

  final colorizeTextStyle = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    fontFamily: 'Inter',
  );
  String? _currentAddress;
  Position? _currentPosition;

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    // Check for location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // Get the current position
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = position;
    });

    // Get the address
    await _getAddressFromLatLng(position);
  }

  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      Placemark place = placemarks[0];
      setState(() {
        _currentAddress =
            '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}';
      });
    } catch (e) {
      print(e);
    }
  }

  sendSosRequest() async {
    await _getCurrentLocation();

    try {
      Map params = {
        "user_id": curUserId.toString(),
        'lat': _currentPosition?.latitude.toString() ?? '',
        'long': _currentPosition?.longitude.toString() ?? '',
        'address': _currentAddress
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Payment/driver_sos_contact"), params);
      Fluttertoast.showToast(msg: response['message']);
    } on TimeoutException catch (_) {
      UI.setSnackBar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _drawerKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: AppTheme.primaryColor,
        title: Text(
          getTranslated(context, "TAKE_RIDE")!,
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        actions: [
          UI.commonIconButton(
            message: "Refresh",
            iconData: Icons.refresh,
            onPressed: () async {
              await getLocation();
              await getProfile();
              await getTodayInfo();
              await getSetting();
              await getCount();
              await getBookInfo();
            },
          ),
          InkWell(
            onTap: () {
              _showEmergencyDialog(context);
              // sendSosRequest();
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Image.asset(
                'assets/sos.png',
                height: 70,
              ),
            ),
          ),
          // UI.commonIconButton(
          //   message: "Subscriptions",
          //   iconData: Icons.subscriptions,
          //   onPressed: ()async {
          //     var result = await Navigator.push(
          //         context,
          //         MaterialPageRoute(
          //             builder: (context) => PlanScreen()));
          //     if (result != null) {
          //
          //     }
          //   },
          // ),
          Stack(
            alignment: Alignment.topRight,
            children: [
              UI.commonIconButton(
                message: "Notifications",
                iconData: Icons.notifications_active,
                onPressed: () async {
                  var result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => NotificationScreen()));
                  if (result != null) {
                    if (result == "yes") {
                      setState(() {
                        count = "0";
                      });
                      return;
                    }
                    getBookingInfo(result);
                  }
                },
              ),
              count != "0"
                  ? Container(
                      width: getWidth(18),
                      height: getWidth(18),
                      margin: EdgeInsets.only(
                          right: getWidth(3), top: getHeight(3)),
                      decoration: boxDecoration(
                          radius: 100, bgColor: MyColorName.primaryLite),
                      child: Center(
                          child: text(count.toString(),
                              fontFamily: fontMedium,
                              fontSize: 14.sp,
                              isCentered: true,
                              textColor: Colors.white)),
                    )
                  : SizedBox(),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size(
            100.w,
            getHeight(50),
          ),
          child: ListTile(
            onTap: () async {
              // var result = await Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //       builder: (context) => MyRidesPage(
              //             selected: 2,
              //           )),
              // );
              // if (result != null) {
              //   getBookInfo();
              // }
            },
            contentPadding: EdgeInsets.symmetric(horizontal: 10),
            leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: image != ""
                    ? Image.network(
                        image,
                        width: getWidth(60),
                        height: getWidth(60),
                        fit: BoxFit.fill,
                        colorBlendMode: profileStatus == "0"
                            ? BlendMode.hardLight
                            : BlendMode.color,
                        color: profileStatus == "0"
                            ? Colors.white.withOpacity(0.4)
                            : Colors.transparent,
                      )
                    : SizedBox()),
            /*Image.asset('assets/delivery_boy.png'),*/
            title: Text(
              '$totalRide ' +
                  getTranslated(context, Strings.RIDES)!.toUpperCase(),
              style: TextStyle(
                color: Colors.white,
              ),
            ),
            subtitle: Text(
              getTranslated(context, Strings.TODAY)!,
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      drawer: AppDrawer(
        onResult: (result) {
          if (result != null) {
            setState(() {
              saveStatus = false;
            });
            getLocation();
            getProfile();
            getTodayInfo();
            getBookInfo();
          }
        },
      ),
      body: RefreshIndicator(
        onRefresh: () {
          return Future(() => null);
        },
        child: WillPopScope(
          onWillPop: onWill,
          child: SafeArea(
            child: latitude != 0
                ? Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      MapPage(
                        false,
                        live: false,
                        SOURCE_LOCATION: LatLng(latitude, longitude),
                      ),
                      model != null
                          ? Card(
                              margin: EdgeInsets.all(8.0),
                              child: SingleChildScrollView(
                                child: Container(
                                  padding: EdgeInsets.all(getWidth(15)),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      text(
                                          "Ride Info (Id: ${model!.bookingId})",
                                          fontSize: 15.sp,
                                          fontFamily: fontBold,
                                          textColor: Colors.black),
                                      Divider(),
                                      boxHeight(5),
                                      _rideAreaRow(Colors.green, model!.pickupArea,
                                          model!.pickupAddress),
                                      boxHeight(5),
                                      model!.dropAddress != null
                                          ? _rideAreaRow(Colors.red,
                                              model!.dropArea, model!.dropAddress)
                                          : SizedBox(),
                                      boxHeight(5),
                                      Divider(),
                                      boxHeight(5),
                                      model!.bookingType
                                              .toString()
                                              .contains("Rental Booking")
                                          ? SizedBox.shrink()
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                text("Payment Mode : ",
                                                    fontSize: 15.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                                text(
                                                    model!.paymentMedia
                                                        .toString(),
                                                    fontSize: 15.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                              ],
                                            ),
                                      boxHeight(5),
                                      !model!.bookingType
                                              .toString()
                                              .contains("Point")
                                          ? AnimatedTextKit(
                                              animatedTexts: [
                                                ColorizeAnimatedText(
                                                  "Date Time ${_formatDate(model!.pickupDate)} ${model!.pickupTime}",
                                                  textStyle: colorizeTextStyle,
                                                  colors: colorizeColors,
                                                ),
                                              ],
                                              pause:
                                                  Duration(milliseconds: 100),
                                              isRepeatingAnimation: true,
                                              totalRepeatCount: 100,
                                              onTap: () {
                                                print("Tap Event");
                                              },
                                            )
                                          : SizedBox(),
                                      // !model!.bookingType
                                      //         .toString()
                                      //         .contains("Point")
                                      //     ? AnimatedTextKit(
                                      //         animatedTexts: [
                                      //           ColorizeAnimatedText(
                                      //             "Date Time ${model!.pickupDate} ${model!.pickupTime}",
                                      //             textStyle: colorizeTextStyle,
                                      //             colors: colorizeColors,
                                      //           ),
                                      //         ],
                                      //         pause:
                                      //             Duration(milliseconds: 100),
                                      //         isRepeatingAnimation: true,
                                      //         totalRepeatCount: 100,
                                      //         onTap: () {
                                      //           print("Tap Event");
                                      //         },
                                      //       )
                                      //     : SizedBox(),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Trip Type : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(model!.tripType.toString(),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Vehicle Model : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(model!.vehicleModel.toString(),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Gare Type : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(model!.manualType.toString(),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Estimate Fare : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(
                                              "₹" +
                                                  (double.tryParse(model!
                                                                  .baseFare
                                                                  ?.toString() ??
                                                              '') ??
                                                          0.0)
                                                      .toStringAsFixed(2),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Per Hour Charge: ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(
                                              "₹" +
                                                  model!.perHourCharge
                                                      .toString(),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Night Hours : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(
                                              "₹" +
                                                  model!.nightHours.toString(),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Night Charge : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(
                                              "₹" +
                                                  (double.tryParse(model!
                                                                  .nightCharge
                                                                  ?.toString() ??
                                                              '') ??
                                                          0.0)
                                                      .toStringAsFixed(2),
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          text("Duration : ",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                          text(model?.duration ?? "0hr",
                                              fontSize: 15.sp,
                                              fontFamily: fontMedium,
                                              textColor: Colors.black),
                                        ],
                                      ),
                                      boxHeight(5),
                                      Container(
                                        child: Column(
                                          children: [
                                            model!.baseFare != null &&
                                                    (double.tryParse(model!
                                                                    .baseFare
                                                                    ?.toString() ??
                                                                '') ??
                                                            0.0) >
                                                        0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Base fare : ",
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              (double.tryParse(model!
                                                                              .baseFare
                                                                              ?.toString() ??
                                                                          '') ??
                                                                      0.0)
                                                                  .toStringAsFixed(
                                                                      2),
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            model!.ratePerKm != null &&
                                                    (double.tryParse(model!.km
                                                                    ?.toString() ??
                                                                '') ??
                                                            0.0) >=
                                                        2 &&
                                                    (double.tryParse((model!
                                                                        .ratePerKm
                                                                        ?.toString() ??
                                                                    '')
                                                                .replaceAll(
                                                                    ',', '')) ??
                                                            0.0) >
                                                        0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text(
                                                          "${model!.km.toString()} Kilometers : ",
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              model!.ratePerKm
                                                                  .toString()
                                                                  .replaceAll(
                                                                      ",", ""),
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            model!.timeAmount != null &&
                                                    (double.tryParse(model!
                                                                    .timeAmount
                                                                    ?.toString() ??
                                                                '') ??
                                                            0.0) >
                                                        0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text(
                                                          "${model!.totalTime.toString()} Minutes : ",
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              model!.timeAmount
                                                                  .toString(),
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            (double.tryParse(model!
                                                                .surgeAmount ??
                                                            '0.0') ??
                                                        0.0) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Surge Amount : ",
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              (model?.surgeAmount ??
                                                                  ""),
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            (double.tryParse(model
                                                                ?.promoDiscount ??
                                                            '0') ??
                                                        0.0) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Promo Discount : ",
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "-₹" +
                                                              (double.tryParse(model!
                                                                              .promoDiscount
                                                                              ?.toString() ??
                                                                          '') ??
                                                                      0.0)
                                                                  .toStringAsFixed(
                                                                      2),
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            Divider(),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                text("Total : ",
                                                    fontSize: 15.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                                text("₹" + "${model?.amount}",
                                                    fontSize: 15.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                              ],
                                            ),
                                            boxHeight(5),
                                          ],
                                        ),
                                      ),
                                      boxHeight(5),
                                      !acceptStatus
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                InkWell(
                                                  onTap: () async {
                                                    if (currentBookingStatus ==
                                                        true) {
                                                      setState(() {
                                                        acceptStatus = true;
                                                        condition = true;
                                                      });
                                                      bookingStatus(
                                                          model!.id.toString(),
                                                          "1");
                                                    } else {
                                                      setState(() {
                                                        condition = true;
                                                        model = null;
                                                      });
                                                      setSnackbar(
                                                          "Ride is Cancelled by User",
                                                          context);
                                                      print("CANCELLED");
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 30.w,
                                                    height: 5.h,
                                                    decoration: boxDecoration(
                                                        radius: 5,
                                                        bgColor: MyColorName
                                                            .primaryLite),
                                                    child: Center(
                                                        child: text("Accept",
                                                            fontFamily:
                                                                fontMedium,
                                                            fontSize: 16.sp,
                                                            isCentered: true,
                                                            textColor:
                                                                Colors.white)),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      acceptStatus = true;
                                                    });
                                                    bookingStatus(
                                                        model!.id.toString(),
                                                        "2");

                                                    // Navigator.push(context, MaterialPageRoute(builder: (context)=>FindingRidePage()));
                                                  },
                                                  child: Container(
                                                    width: 30.w,
                                                    height: 5.h,
                                                    decoration: boxDecoration(
                                                        radius: 5,
                                                        bgColor: Colors.grey),
                                                    child: Center(
                                                        child: text("Reject",
                                                            fontFamily:
                                                                fontMedium,
                                                            fontSize: 16.sp,
                                                            isCentered: true,
                                                            textColor:
                                                                Colors.white)),
                                                  ),
                                                ),
                                              ],
                                            )
                                          : Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : SizedBox(),
                    ],
                  )
                : Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              boxHeight(5),
              Card(
                elevation: 6,
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white),
                  padding: EdgeInsets.all(5.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: dataList.map((e) {
                      int i = dataList.indexWhere((element) => element == e);
                      return InkWell(
                        onTap: () {
                          if (i == 2 && homeAddress == "") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => AddressScreen()),
                            );

                            setSnackbar("Please Add Address First", context);
                            return;
                          }
                          setState(() {
                            current = i;
                          });
                          if (current == 0) {
                            updateStatus("1");
                          } else if (current == 2) {
                            updateStatus("3");
                          } else {
                            updateStatus("2");
                          }
                        },
                        child: Row(
                          children: [
                            Container(
                              color: i == current
                                  ? AppTheme.primaryColor
                                  : Colors.white,
                              padding: EdgeInsets.all(getWidth(5)),
                              child: Text(e,
                                  style: TextStyle(
                                    color: i != current
                                        ? AppTheme.primaryColor
                                        : Colors.white,
                                    fontSize: 16.0,
                                  )),
                            ),
                            e != "Offline"
                                ? Container(
                                    height: 10, child: VerticalDivider())
                                : SizedBox(),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              boxHeight(5),
              Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  elevation: 5,
                  child: Container(
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.symmetric(
                          horizontal: 8, vertical: getHeight(10)),
                      margin: EdgeInsets.symmetric(horizontal: 8),
                      child:
                          // walletAccount != "" &&
                          //         double.parse(walletAccount) < minimumBal
                          //     ?
                          // InkWell(
                          //         onTap: () async {
                          //           var result = await Navigator.push(
                          //             context,
                          //             MaterialPageRoute(
                          //                 builder: (context) => WalletPage()),
                          //           );
                          //           if (result != null) {
                          //             setState(() {
                          //               saveStatus = false;
                          //             });
                          //             getLocation();
                          //             getProfile();
                          //             getTodayInfo();
                          //             getBookInfo();
                          //           }
                          //         },
                          //         child: Container(
                          //           margin: EdgeInsets.only(
                          //               top: getHeight(5), bottom: getHeight(10)),
                          //           width: getWidth(350),
                          //           child: text(
                          //               "Note-You need to add minimum \u{20B9}${minimumBal} to get booking request.",
                          //               fontSize: 10.sp,
                          //               fontFamily: fontMedium,
                          //               isCentered: true,
                          //               textColor: Colors.white),
                          //         ),
                          //       ):
                          Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Spacer(),
                          SizedBox(
                            width: 44,
                          ),
                          CircleAvatar(
                            radius: 5,
                            backgroundColor:
                                current != 1 ? onlineColor : offlineColor,
                          ),
                          SizedBox(
                            width: 12,
                          ),
                          GestureDetector(
                              onTap: () {
                                /*setState(() {
                                  if (current == 0) {
                                    current = 1;
                                  } else {
                                    current = 0;
                                  }
                                });*/
                              },
                              child: Text(
                                  current != 1
                                      ? getTranslated(
                                              context, Strings.YOU_RE_ONLINE)!
                                          .toUpperCase()
                                      : getTranslated(
                                              context, Strings.YOU_RE_OFFLINE)!
                                          .toUpperCase(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium!
                                      .copyWith(
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5))),
                          SizedBox(
                            width: 65,
                          ),
                          Spacer(),
                        ],
                      ))),
              /* walletAccount!=""&&double.parse(walletAccount)<500?InkWell(
                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  WalletPage()),
                  );
                },
                child: Container(
                  margin: EdgeInsets.only(top: getHeight(5),bottom: getHeight(10)),
                  width: getWidth(350),
                  child: text("Note-You need to add minimum \u{20B9}${minimumBal} to get booking request.",
                      fontSize: 10.sp,
                      fontFamily: fontMedium,
                      isCentered: true,

                      textColor: Colors.red
                  ),
                ),
              ):SizedBox(),*/
            ],
          ),
        ),
      ),
    );
  }

  getDifference() {
    String date = bookModel!.pickupDate.toString();
    DateTime temp = DateTime.parse(date.replaceAll(" ", ""));
    print(temp);
    print(date);
    if (temp.day == DateTime.now().day) {
      String time = bookModel!.pickupTime.toString().split(" ")[0];
      int i = 0;
      if (bookModel!.pickupTime.toString().split(" ").length > 1 &&
          bookModel!.pickupTime.toString().split(" ")[1].toLowerCase() ==
              "pm") {
        i = 12;
      }
      print(time);
      if (time != "") {
        DateTime temp = DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
            int.parse(time.split(":")[0]) + i,
            int.parse(time.split(":")[1]));
        print("check" + temp.difference(DateTime.now()).inHours.toString());
        print(temp);
        print(DateTime.now());
        print(temp.difference(DateTime.now()).inHours);
        print(1 > temp.difference(DateTime.now()).inHours);
        return 1 > temp.difference(DateTime.now()).inHours;
      } else {
        return true;
      }
    } else {
      print(false);
      return false;
    }
  }

// Method to fetch emergency numbers
  Future<SosModel?> fetchEmergencyNumbers() async {
    try {
      var request = http.Request(
        'POST',
        Uri.parse(
            'https://developmentalphawizz.com/eco_rider/api/Sos/getEmergency_numbers'),
      );

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print(responseBody);

        Map<String, dynamic> jsonData = json.decode(responseBody);
        return SosModel.fromJson(jsonData);
      } else {
        print(response.reasonPhrase);
        return null;
      }
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

// Method to make phone call
  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      print('Could not launch $phoneNumber');
    }
  }

// Method to show emergency dialog
  void _showEmergencyDialog(BuildContext context) async {
    // Show loading dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    // Fetch emergency numbers
    SosModel? sosModel = await fetchEmergencyNumbers();

    // Close loading dialog
    Navigator.pop(context);

    // Show emergency numbers dialog
    if (sosModel != null && sosModel.data != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.red.shade50, Colors.white],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Icon(
                        Icons.emergency,
                        color: Colors.red,
                        size: 30,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Emergency Numbers',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade900,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Police Number
                  if (sosModel.data!.policeNumber != null)
                    _buildEmergencyCard(
                      context,
                      'Police',
                      sosModel.data!.policeNumber!,
                      Icons.local_police,
                      Colors.blue,
                    ),

                  SizedBox(height: 15),

                  // Ambulance Number
                  if (sosModel.data!.ambulanceNumber != null)
                    _buildEmergencyCard(
                      context,
                      'Ambulance',
                      sosModel.data!.ambulanceNumber!,
                      Icons.local_hospital,
                      Colors.red,
                    ),

                  SizedBox(height: 15),

                  // Fire Number
                  if (sosModel.data!.fireNumber != null)
                    _buildEmergencyCard(
                      context,
                      'Fire',
                      sosModel.data!.fireNumber!,
                      Icons.local_fire_department,
                      Colors.orange,
                    ),

                  SizedBox(height: 20),

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: MyColorName.primaryLite,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white, // ðŸ‘ˆ Text color
                        fontSize: 16,
                      ),
                    ),
                  ),

                  // Close Button
                  // TextButton(
                  //   onPressed: () {
                  //     Navigator.pop(context);
                  //   },
                  //   child: Text(
                  //     'Close',
                  //     style: TextStyle(
                  //       color: Colors.grey.shade700,
                  //       fontSize: 16,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content:
                Text('Unable to fetch emergency numbers. Please try again.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  bool _hasRideValue(dynamic value) {
    if (value == null) return false;
    final text = value.toString().trim();
    return text.isNotEmpty && text.toLowerCase() != 'null';
  }

  String _rideAreaText(dynamic area, dynamic address) {
    if (_hasRideValue(area)) {
      return area.toString().trim();
    }
    if (!_hasRideValue(address)) return '';
    final parts = address
        .toString()
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 3) return parts[2];
    if (parts.length >= 2) return parts[1];
    return parts.isNotEmpty ? parts.first : '';
  }

  Widget _rideAddressWithBoldArea(String fullAddress, String areaText) {
    final baseStyle = TextStyle(
      fontSize: 15.sp,
      fontFamily: fontRegular,
      color: Colors.black,
    );
    final boldStyle = TextStyle(
      fontSize: 15.sp,
      fontFamily: fontBold,
      fontWeight: FontWeight.bold,
      color: Colors.black,
    );

    if (!_hasRideValue(fullAddress)) {
      return Text('--', style: baseStyle);
    }

    final address = fullAddress.trim();
    if (areaText.isEmpty) {
      return Text(address, style: baseStyle);
    }

    final index = address.toLowerCase().indexOf(areaText.toLowerCase());
    if (index >= 0) {
      return RichText(
        text: TextSpan(
          style: baseStyle,
          children: [
            if (index > 0) TextSpan(text: address.substring(0, index)),
            TextSpan(
              text: address.substring(index, index + areaText.length),
              style: boldStyle,
            ),
            if (index + areaText.length < address.length)
              TextSpan(text: address.substring(index + areaText.length)),
          ],
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: areaText.toUpperCase(), style: boldStyle),
          TextSpan(text: ', $address'),
        ],
      ),
    );
  }

  Widget _rideAreaRow(Color dotColor, dynamic area, dynamic address) {
    final fullAddress =
        _hasRideValue(address) ? address.toString().trim() : '';
    final areaText = _rideAreaText(area, address);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 10,
          width: 10,
          margin: EdgeInsets.only(top: 4),
          decoration: boxDecoration(radius: 100, bgColor: dotColor),
        ),
        boxWidth(10),
        Expanded(
          child: _rideAddressWithBoldArea(fullAddress, areaText),
        ),
      ],
    );
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return "";
    try {
      DateTime dateTime = DateTime.parse(date);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  Widget _buildEmergencyCard(
    BuildContext context,
    String title,
    String number,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        makePhoneCall(number);
      },
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            SizedBox(width: 15),

            // Title and Number
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),

            // Call Icon
            Icon(
              Icons.phone,
              color: color,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
