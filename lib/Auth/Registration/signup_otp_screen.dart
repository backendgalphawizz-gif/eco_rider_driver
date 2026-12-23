import 'dart:async';
import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:sizer/sizer.dart';

import '../../utils/Session.dart';
import '../../utils/colors.dart';
import 'signUp.dart';

class SignupOtpScreen extends StatefulWidget {
  final String mobile;
  String otp;

  SignupOtpScreen({required this.mobile, required this.otp});

  @override
  State<SignupOtpScreen> createState() => _SignupOtpScreenState();
}

class _SignupOtpScreenState extends State<SignupOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  int _secondsRemaining = 60;
  Timer? _timer;
  bool loading = false;
  bool _resendLoading = false;
  bool isNetwork = false;
  bool _disposed = false;
  var fcmToken;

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
    _disposed = true;
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  getFCM() async {
    final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    try {
      fcmToken = await firebaseMessaging.getToken() ?? "";
    } on FirebaseException {}
  }

  void verifyAndProceed() async {
    setState(() => loading = true);
    try {
      isNetwork = await isNetworkAvailable();
      if (_disposed || !mounted) return;
      if (!isNetwork) {
        setState(() => loading = false);
        UI.setSnackBar("No Internet Connection", context);
        return;
      }
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (!mounted) return;
      Map data = {
        "user_phone": widget.mobile,
        "otp": widget.otp,
        "device_id": androidInfo.id.toString(),
        "fcm_id": fcmToken?.toString() ?? "",
      };
      ApiBaseHelper apiBase = ApiBaseHelper();
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl + "verify_otp_driver"), data);
      if (_disposed || !mounted) return;
      setState(() => loading = false);
      // Proceed to SignUpScr regardless — new user won't have is_active set
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => SignUpScr(mobile: widget.mobile)),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!_disposed && mounted) {
        setState(() => loading = false);
        UI.setSnackBar("Something went wrong", context);
      }
    }
  }

  void resendOtp() async {
    setState(() => _resendLoading = true);
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://developmentalphawizz.com/eco_rider/api/Authentication/api_driver_register_send_otp'),
      );
      request.fields.addAll({'user_phone': widget.mobile});
      final response = await request.send();
      final body = await response.stream.bytesToString();
      final data = json.decode(body);
      if (_disposed || !mounted) return;
      if (data['status'] == true) {
        widget.otp = data['otp'].toString();
        _otpController.clear();
        _startTimer();
        setState(() {});
        UI.setSnackBar('OTP resent successfully', context, color: Colors.green);
      } else {
        UI.setSnackBar(data['message'] ?? 'Failed to resend OTP', context);
      }
    } catch (e) {
      if (!_disposed && mounted)
        UI.setSnackBar("Something went wrong", context);
    } finally {
      if (!_disposed && mounted) setState(() => _resendLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double imgSize = size.width * 0.60;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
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
              color: Colors.white),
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
              // Text(
              //   'Enter OTP',
              //   style: TextStyle(
              //     fontSize: 18.sp,
              //     fontWeight: FontWeight.w900,
              //     color: theme.textTheme.bodyLarge?.color ?? Colors.black,
              //   ),
              // ),
              SizedBox(height: 1.h),
              Text(
                'Enter the 4-digit OTP sent to your mobile number.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: const Color(0xFF9E9E9E),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 0.8.h),
              Text(
                '+91 ${widget.mobile}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: MyColorName.primaryLite,
                ),
              ),
              SizedBox(height: 1.h),

              // ── OTP display row ───────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'OTP : ',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: const Color(0xFF5B5959),
                    ),
                  ),
                  Text(
                    widget.otp,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: MyColorName.primaryLite,
                      letterSpacing: 6,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.5.h),

              // ── OTP PinCode ───────────────────────────────────────────────
              PinCodeTextField(
                appContext: context,
                length: 4,
                keyboardType: TextInputType.number,
                controller: _otpController,
                cursorColor: MyColorName.primaryLite,
                enableActiveFill: true,
                animationType: AnimationType.fade,
                validator: (value) {
                  if ((value ?? '').length < 4) return "OTP length must be 4";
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
                  color: theme.textTheme.bodyLarge?.color ?? Colors.black,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.5.h),

              // ── Verify / loading ──────────────────────────────────────────
              if (!loading) ...[
                GestureDetector(
                  onTap: () {
                    if (_otpController.text.isEmpty ||
                        _otpController.text.length != 4) {
                      UI.setSnackBar("Please Enter Valid OTP", context);
                      return;
                    }
                    if (_otpController.text != widget.otp) {
                      UI.setSnackBar("Wrong OTP", context);
                      return;
                    }
                    verifyAndProceed();
                  },
                  child: Container(
                    height: 6.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: MyColorName.primaryLite,
                    ),
                    child: Center(
                      child: Text(
                        'VERIFY OTP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Center(
                  child: _secondsRemaining > 0
                      ? RichText(
                          text: TextSpan(
                            text: "Resend OTP in ",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16.sp,
                            ),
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
                                  color: MyColorName.primaryLite,
                                  strokeWidth: 2),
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
                    height: 36,
                    width: 36,
                    child: CircularProgressIndicator(
                        color: MyColorName.primaryLite, strokeWidth: 3),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
