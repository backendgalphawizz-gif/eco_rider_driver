import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pristine_andaman_driver/Auth/Registration/signUp.dart';
import 'package:pristine_andaman_driver/Auth/Registration/signup_phone_screen.dart';
import 'package:pristine_andaman_driver/DrawerPages/Profile/my_profile.dart';

import '../../../Api/CustomeButton.dart';
import '../../../utils/ApiBaseHelper.dart';
import '../../../utils/Session.dart';
import '../../../utils/colors.dart';
import '../../../utils/common.dart';
import '../../../utils/constant.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../utils/new_utils/ui.dart';
import '../../Verification/UI/verification_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key, key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _hasInternet = true;

  @override
  void initState() {
    super.initState();
    changePage();
    getFCM();
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    final result = await isNetworkAvailable();
    if (mounted) {
      setState(() {
        _hasInternet = result;
      });
    }
  }

  Widget _buildNoInternet() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 80, color: MyColorName.primaryLite),
              const SizedBox(height: 24),
              Text(
                'No Internet Connection',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Please turn on your internet and tap Refresh to continue.',
                style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 200,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyColorName.primaryLite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Refresh',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onPressed: _checkConnectivity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasInternet) {
      return _buildNoInternet();
    }
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Stack(
          children: [
            customAuthDegine(context, "assets/login.png"),
            Container(
              margin: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height * 0.33),
              height: MediaQuery.of(context).size.height * 0.69,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Color(0xffF6F6F6),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 13,
                    ),
                    Row(
                      children: [
                        Text(
                          'Login',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.center,
                    //   children: [
                    //     Radio(
                    //       value: 'Email',
                    //       groupValue: login,
                    //       onChanged: (value) {
                    //         updateLoginType(value.toString());
                    //       },
                    //       activeColor: MyColorName.primaryLite,
                    //     ),
                    //     Text(
                    //       "Email",
                    //       style: TextStyle(
                    //           color: MyColorName.blackTemp, fontSize: 15),
                    //     ),
                    //     const SizedBox(
                    //       width: 25,
                    //     ),
                    //     Radio(
                    //       value: 'Mobile no.',
                    //       groupValue: login,
                    //       onChanged: (value) {
                    //         updateLoginType(value.toString());
                    //       },
                    //       activeColor: MyColorName.primaryLite,
                    //     ),
                    //     const Text(
                    //       'Mobile No',
                    //       style: TextStyle(
                    //           color: MyColorName.blackTemp, fontSize: 15),
                    //     )
                    //   ],
                    // ),
                    const SizedBox(
                      height: 15,
                    ),
                    // num == 1
                    //     ?
                    TextFormField(
                      maxLength: 10,
                      controller: mobilecontroller,
                      keyboardType: TextInputType.number,
                      cursorColor: MyColorName.primaryLite,
                      decoration: InputDecoration(
                        counterText: "",
                        prefixIcon: const Icon(
                          Icons.call,
                          color: MyColorName.primaryLite,
                          size: 20,
                        ),
                        hintText: 'Mobile Number',
                        hintStyle: const TextStyle(
                            fontSize: 13, color: Color(0xFF9E9E9E)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0), width: 1)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: MyColorName.primaryLite, width: 1.5)),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Colors.red, width: 1)),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Colors.red, width: 1.5)),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please Enter Mobile Number';
                        } else if (value.length < 10) {
                          return 'Please Enter Valid Mobile Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    // InkWell(
                    //   onTap: () {
                    //     if (_formKey.currentState!.validate()) {
                    //       loginUser();
                    //       //  Navigator.push(context, MaterialPageRoute(builder: (context) => Dashboard(),));
                    //     }
                    //   },
                    //   child: !isLoading
                    //       ? Container(
                    //           height: 50,
                    //           width: 300,
                    //           decoration: BoxDecoration(
                    //               borderRadius: BorderRadius.circular(5),
                    //               color: MyColorName.primaryLite),
                    //           child: Center(
                    //             child: Text(
                    //               "Login",
                    //               style: TextStyle(
                    //                   color: Colors.white, fontSize: 18),
                    //             ),
                    //           ),
                    //         )
                    //       : LoadingWidget(context),
                    // ),
                    InkWell(
                      onTap: isLoading
                          ? null
                          : () {
                              // Disable tap if loading
                              if (_formKey.currentState!.validate()) {
                                loginUser();
                              }
                            },
                      child: Opacity(
                        opacity: isLoading ? 0.6 : 1.0,
                        child: Container(
                          height: 52,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: MyColorName.primaryLite,
                          ),
                          child: Center(
                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Send OTP',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 80,
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupPhoneScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            " Sign Up",
                            style: TextStyle(
                                color: MyColorName.primaryLite,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 100,
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool loading = false;

  // loginUser() async {
  //   await App.init();
  //   isNetwork = await isNetworkAvailable();
  //   if (isNetwork) {
  //     try {
  //       DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  //       AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
  //       Map data;
  //       data = {
  //         "user_phone": mobilecontroller.text.trim().toString(),
  //         "fcm_id": fcmToken.toString(),
  //         "device_id": androidInfo.id.toString(),
  //       };
  //       print('token:_____${data}______');
  //       print('PrintData:_____${data}______');
  //       Map response = await apiBase.postAPICall(
  //           Uri.parse(baseUrl + "send_otp_driver"), data);
  //       print(response);
  //       bool status = true;
  //       String msg = response['message'];
  //       setState(() {
  //         loading = false;
  //       });
  //
  //       if (response['status']) {
  //         UI.setSnackBar(msg, context, color: Colors.green);
  //         //navigateScreen(context, RegisterPage(_numberController.text.trim()));
  //         navigateScreen(
  //             context,
  //             VerificationPage(mobilecontroller.text.trim().toString(),
  //                 response['otp'].toString()));
  //         // navigateScreen(context, VerificationPage(_numberController.text.trim()));
  //       } else {
  //         UI.setSnackBar(msg, context);
  //         if (msg.contains("Approve")) {
  //           showDialog(
  //               context: context,
  //               barrierDismissible: false,
  //               builder: (BuildContext context) {
  //                 return AlertDialog(
  //                   title: Text("Alert"),
  //                   content: Text("Wait For Admin Approval"),
  //                   actions: <Widget>[
  //                     ElevatedButton(
  //                         child: Text('OK'),
  //                         style: ButtonStyle(
  //                           backgroundColor: MaterialStateProperty.all(
  //                               MyColorName.primaryLite),
  //                         ),
  //                         /* shape: RoundedRectangleBorder(
  //                                   side: BorderSide(color: Colors.transparent)),
  //                               textColor: Theme.of(context).colorScheme.primary,*/
  //                         onPressed: () async {
  //                           Navigator.pushAndRemoveUntil(
  //                               context,
  //                               MaterialPageRoute(
  //                                 builder: (context) => LoginScreen(),
  //                               ),
  //                               (route) => false);
  //                         }),
  //                   ],
  //                 );
  //               });
  //         } else {
  //           // navigateScreen(
  //           //     context, RegisterPage(_numberController.text.trim()));
  //         }
  //       }
  //     } on TimeoutException catch (_) {
  //       UI.setSnackBar("Something Went Wrong", context);
  //       setState(() {
  //         loading = false;
  //       });
  //     }
  //   } else {
  //     UI.setSnackBar("No Internet Connection", context);
  //     setState(() {
  //       loading = false;
  //     });
  //   }
  // }
  loginUser() async {
    if (isLoading) return;
    // Set synchronously before any await to block rapid re-taps
    isLoading = true;
    setState(() {});

    try {
      await App.init();
      isNetwork = await isNetworkAvailable();

      if (!isNetwork) {
        setState(() {
          isLoading = false;
          _hasInternet = false;
        });
        return;
      }

      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      Map data = {
        "user_phone": mobilecontroller.text.trim().toString(),
        "fcm_id": fcmToken.toString(),
        "device_id": androidInfo.id.toString(),
      };

      print('token:_____${data}______');
      print('PrintData:_____${data}______');

      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl + "send_otp_driver"), data);
      print(response);

      String msg = response['message'];

      if (response['status']) {
        UI.setSnackBar(msg, context, color: Colors.green);
        navigateScreen(
            context,
            VerificationPage(mobilecontroller.text.trim().toString(),
                response['otp'].toString()));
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
                                builder: (context) => LoginScreen(),
                              ),
                              (route) => false);
                        }),
                  ],
                );
              });
        } else {
          UI.setSnackBar(msg, context);
        }
      }
    } on TimeoutException catch (_) {
      UI.setSnackBar("Something Went Wrong", context);
    } catch (e) {
      UI.setSnackBar("Error: ${e.toString()}", context);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  var fcmToken;
  getFCM() async {
    final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
    try {
      fcmToken = await _firebaseMessaging.getToken() ?? "";
    } on FirebaseException {}
  }

  TextEditingController mobilecontroller = TextEditingController();
  bool isLoading = false;

  bool _obscureText = true;
  String login = 'Email';

  void updateLoginType(String value) {
    if (value == 'Email') {
      num = 0;
    } else {
      num = 1;
    }
    login = value;

    setState(() {});
  }

  int num = 0;

  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  changePage() async {
    await App.init();

    print('${App.localStorage.getString("userId")}__________Sdadsa');
    if (App.localStorage.getString("userId") != null) {
      curUserId = App.localStorage.getString("userId").toString();

      Navigator.popAndPushNamed(context, "/");
      /*Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => OfflinePage("")),
          (route) => false);*/
      return;
    }
    if (App.localStorage.getString("userProfileId") != null) {
      curUserId = App.localStorage.getString("userProfileId").toString();

      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MyProfilePage()),
          (route) => false);
      return;
    }
  }
}
