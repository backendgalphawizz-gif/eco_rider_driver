import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:pristine_andaman_driver/Auth/Login/UI/login_page.dart';
import 'package:pristine_andaman_driver/Auth/Verification/UI/verification_interactor.dart';
import 'package:pristine_andaman_driver/Components/button_custom.dart';
import 'package:pristine_andaman_driver/DrawerPages/Profile/my_profile.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:sizer/sizer.dart';

class VerificationUI extends StatefulWidget {
  final VerificationInteractor verificationInteractor;
  String mobile, otp;

  VerificationUI(this.verificationInteractor, this.mobile, this.otp);

  @override
  _VerificationUIState createState() => _VerificationUIState();
}

class _VerificationUIState extends State<VerificationUI> {
  final TextEditingController _otpController = TextEditingController();

  var snackBar = SnackBar(
    content: Text('Can not Empty!'),
  );

  int _secondsRemaining = 60;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    getFCM();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double imgSize = size.width * 0.60;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: MyColorName.primaryLite,
        title: Text(
          "OTP VERIFICATION",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 2.h),
              Center(
                child: Image.asset(
                  "assets/otp_verify.png",
                  height: imgSize,
                  width: imgSize,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'OTP Verification',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Enter the 4-digit OTP sent to your mobile number.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: MyColorName.textColor,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                widget.mobile,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: MyColorName.primaryLite,
                ),
              ),
              Text(
                "OTP : " + widget.otp,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: MyColorName.primaryLite,
                ),
              ),
              SizedBox(height: 2.5.h),
              PinCodeTextField(
                appContext: context,
                length: 4,
                keyboardType: TextInputType.number,
                controller: _otpController,
                cursorColor: MyColorName.primaryLite,
                enableActiveFill: true,
                animationType: AnimationType.fade,
                validator: (value) {
                  if ((value ?? '').length < 4) return "Enter 4-digit OTP";
                  return null;
                },
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: size.width * 0.14,
                  fieldWidth: size.width * 0.14,
                  activeColor: MyColorName.primaryLite,
                  activeFillColor: Colors.white,
                  selectedColor: MyColorName.primaryLite,
                  selectedFillColor: const Color(0xFFFFF3EE),
                  inactiveColor: const Color(0xFFE0E0E0),
                  inactiveFillColor: const Color(0xFFF6F6F6),
                  disabledColor: const Color(0xFFE0E0E0),
                  borderWidth: 1.5,
                ),
                textStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.5.h),
              if (!loading) ...[
                GestureDetector(
                  onTap: () {
                    if (_otpController.text.isEmpty ||
                        _otpController.text.length != 4) {
                      UI.setSnackBar("Please Enter Valid Otp", context);
                      return;
                    }
                    if (_otpController.text != widget.otp) {
                      UI.setSnackBar("Wrong Otp", context);
                      return;
                    }
                    setState(() => loading = true);
                    loginUser();
                  },
                  child: ButtonCustom(title: 'VERIFY OTP'),
                ),
                SizedBox(height: 2.h),
                Center(
                  child: _secondsRemaining > 0
                      ? RichText(
                          text: TextSpan(
                            text: "Resend OTP in ",
                            style:
                                TextStyle(color: Colors.grey, fontSize: 16.sp),
                            children: [
                              TextSpan(
                                text: "$_secondsRemaining s",
                                style: const TextStyle(
                                  color: MyColorName.primaryLite,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )
                      : _resendLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: MyColorName.primaryLite,
                              ),
                            )
                          : GestureDetector(
                              onTap: resendOtp,
                              child: Text(
                                'Resend OTP',
                                style: TextStyle(
                                  color: MyColorName.primaryLite,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                ),
                SizedBox(height: 4.h),
              ] else
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      color: MyColorName.primaryLite,
                      strokeWidth: 3,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  var fcmToken;
  getFCM() async {
    final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
    try {
      fcmToken = await _firebaseMessaging.getToken() ?? "";
    } on FirebaseException {}
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool loading = false;
  bool _resendLoading = false;

  loginUser() async {
    print("this is fcm Token $fcmToken");
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        Map data;
        data = {
          "user_phone": widget.mobile.trim().toString(),
          "otp": widget.otp.toString(),
          "device_id": androidInfo.id.toString(),
          "fcm_id": fcmToken.toString()
        };
        print('PrindsfsgtData:_____${data}______');
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "verify_otp_driver"), data);
        print(response);
        bool status = true;
        String msg = response['message'];
        setState(() {
          loading = false;
        });

        if (response['status']) {
          if (response['data']['is_active'].toString() == "0") {
            showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text("Alert"),
                    content: Text("Wait For Admin Approval"),
                    actions: <Widget>[
                      ElevatedButton(
                          child: Text('OK'),
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.all(
                                MyColorName.primaryLite),
                          ),
                          onPressed: () async {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => LoginPage()),
                                (route) => false);
                          }),
                    ],
                  );
                });
            return;
          }

          UI.setSnackBar(msg, context, color: Colors.green);

          print(
              '${response['data']['is_active'].toString()}___fsdfs__${response['data']['reject'].toString()}');
          if (response['data']['is_active'].toString() == "1" &&
              response['data']['reject'].toString() == "1") {
            App.localStorage
                .setString("userProfileId", response['data']['id'].toString());
            curUserId = response['data']['id'].toString();
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => MyProfilePage()),
                (route) => false);
          } else {
            App.localStorage
                .setString("userId", response['data']['id'].toString());
            curUserId = response['data']['id'].toString();
            print('fhskjksfhshdf_________${curUserId}');
            Navigator.popAndPushNamed(context, "/");
            /*Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => OfflinePage("")),
                (route) => false);*/
          }
        } else {}
      } on TimeoutException catch (_) {
        UI.setSnackBar("Something Went Wrong", context);
        setState(() {
          loading = false;
        });
      }
    } else {
      UI.setSnackBar("No Internet Connection", context);
      setState(() {
        loading = false;
      });
    }
  }

  resendOtp() async {
    setState(() {
      _resendLoading = true;
    });
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        Map data;
        data = {
          "user_phone": widget.mobile,
          "fcm_id": fcmToken.toString(),
          "device_id": androidInfo.id.toString(),
        };
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "send_otp_driver"), data);
        print(response);
        bool status = true;
        String msg = response['message'];
        setState(() {
          _resendLoading = false;
        });

        if (response['status']) {
          UI.setSnackBar('Resend OTP Successfully', context,
              color: Colors.green);
          widget.otp = response['otp'].toString();
          _startTimer();
          setState(() {});
          //navigateScreen(context, RegisterPage(_numberController.text.trim()));
          // navigateScreen(
          //     context,
          //     VerificationPage(_numberController.text.trim().toString(),
          //         response['otp'].toString()));
          // navigateScreen(context, VerificationPage(_numberController.text.trim()));
        } else {
          if (msg.contains("Approve")) {
            showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text("Alert"),
                    content: Text("Wait For Admin Approval"),
                    actions: <Widget>[
                      ElevatedButton(
                          child: Text('OK'),
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.all(
                                MyColorName.primaryLite),
                          ),
                          onPressed: () async {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => LoginPage()),
                                (route) => false);
                          }),
                    ],
                  );
                });
            /* showDialog(
                context: context,
                builder: (context) {
                  return Dialog(
                    child: Container(
                      padding: EdgeInsets.all(getWidth(10)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          text("Wait For Admin Approval",
                            fontFamily: fontMedium,
                            textColor: Colors.black,
                            isCentered:   true,
                            fontSize: 10.sp,),
                          boxHeight(20),
                          ElevatedButton(onPressed: (){
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => LoginPage()),
                                    (route) => false);
                          }, child: text("OK", fontFamily: fontMedium,
                            textColor: Colors.white,
                            isCentered:   true,
                            fontSize: 10.sp,))
                        ],
                      ),),
                  );
                });*/
          } else {
            UI.setSnackBar(msg, context);
          }
        }
      } on TimeoutException catch (_) {
        UI.setSnackBar("Something Went Wrong", context);
        setState(() {
          _resendLoading = false;
        });
      }
    } else {
      UI.setSnackBar("No Internet Connection", context);
      setState(() {
        _resendLoading = false;
      });
    }
  }
}
